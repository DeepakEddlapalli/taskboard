
pipeline {

    agent any

    tools {
        jdk 'JDK21'
        maven 'Maven3'
    }

    environment {
        AWS_DEFAULT_REGION = 'ap-southeast-2'

        // Existing ECR repository confirmed in AWS
        ECR_REPOSITORY = 'devops-taskboard-backend'

        // Jenkins Kubernetes configuration
        KUBECONFIG = '/var/lib/jenkins/.kube/config'
    }

    

    stages {

        // 1. Get source code from GitHub
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        // 2. Build Spring Boot application
        stage('Maven Build') {
            steps {
                sh '''
                    set -eu

                    echo "Building Taskboard application"

                    mvn -B clean verify

                    JAR_FILE=$(find target \
                      -maxdepth 1 \
                      -type f \
                      -name "*.jar" \
                      ! -name "*-sources.jar" \
                      ! -name "*-javadoc.jar" \
                      | head -n 1)

                    if [ -z "$JAR_FILE" ]; then
                        echo "Executable JAR not found"
                        exit 1
                    fi

                    echo "Using JAR: $JAR_FILE"

                    cp "$JAR_FILE" taskboard.jar

                    ls -lh taskboard.jar
                '''
            }
        }

        // 3. Analyze code using SonarQube
        
stage('SonarQube Analysis') {
    steps {
        withSonarQubeEnv('SonarQube-Server1') {
            sh '''
                mvn -B \
                  org.sonarsource.scanner.maven:sonar-maven-plugin:3.11.0.3922:sonar \
                  -Dsonar.projectKey=taskboard
            '''
        }
    }
}


 
        // 4. Prepare AWS ECR image details
        stage('Prepare Image') {
            steps {
                script {

                    env.AWS_ACCOUNT_ID = sh(
                        script: 'aws sts get-caller-identity --query Account --output text',
                        returnStdout: true
                    ).trim()

                    env.ECR_REGISTRY =
                        "${env.AWS_ACCOUNT_ID}.dkr.ecr.${env.AWS_DEFAULT_REGION}.amazonaws.com"

                    env.GIT_SHORT = sh(
                        script: 'git rev-parse --short HEAD',
                        returnStdout: true
                    ).trim()

                    env.IMAGE_TAG =
                        "${env.BUILD_NUMBER}-${env.GIT_SHORT}"

                    env.IMAGE_URI =
                        "${env.ECR_REGISTRY}/${env.ECR_REPOSITORY}:${env.IMAGE_TAG}"

                    echo "Image to build: ${env.IMAGE_URI}"
                }
            }
        }

        // 5. Build Docker image
        stage('Docker Build') {
            steps {
                sh '''
                    set -eu

                    echo "Building Docker image"

                    docker build -t "$IMAGE_URI" .

                    docker images
                '''
            }
        }

        // 6. Scan Docker image using Trivy
        stage('Trivy Security Scan') {
            steps {
                sh '''
                    set -eu

                    echo "Scanning Docker image with Trivy"

                    trivy image \
                      --exit-code 0 \
                      --severity HIGH,CRITICAL \
                      --ignore-unfixed \
                      "$IMAGE_URI"
                '''
            }
        }

        // 7. Push Docker image to AWS ECR
        stage('Push Image to ECR') {
            steps {
                sh '''
                    set -eu

                    echo "Logging in to AWS ECR"

                    aws ecr get-login-password \
                      --region "$AWS_DEFAULT_REGION" \
                    | docker login \
                      --username AWS \
                      --password-stdin "$ECR_REGISTRY"

                    echo "Pushing image to ECR"

                    docker push "$IMAGE_URI"
                '''
            }
        }
        // Auto ECR token

        stage('Refresh ECR Credentials') {
    steps {
        sh '''
            set +x

            ECR_PASSWORD=$(aws ecr get-login-password \
                --region ap-southeast-2)

            kubectl create secret docker-registry ecr-registry \
                --docker-server=456232107484.dkr.ecr.ap-southeast-2.amazonaws.com \
                --docker-username=AWS \
                --docker-password="$ECR_PASSWORD" \
                --namespace=default \
                --dry-run=client -o yaml | kubectl apply -f -

            unset ECR_PASSWORD
        '''
    }
}

        // 8. Deploy application to K3s Kubernetes
        stage('Deploy to Kubernetes') {
            steps {
                sh '''
                    set -eu

                    echo "Checking Kubernetes access"

                    kubectl get nodes

                    echo "Refreshing ECR image pull secret"

                    ECR_PASSWORD=$(aws ecr get-login-password \
                      --region "$AWS_DEFAULT_REGION")

                    kubectl create secret docker-registry ecr-registry \
                      --docker-server="$ECR_REGISTRY" \
                      --docker-username=AWS \
                      --docker-password="$ECR_PASSWORD" \
                      --namespace default \
                      --dry-run=client \
                      -o yaml | kubectl apply -f -

                    echo "Updating Kubernetes deployment image"

                    sed -i -E \
                      "s|(^[[:space:]]*image:[[:space:]]*).*$|\\1${IMAGE_URI}|" \
                      k8s/deployment.yaml

                    echo "Applying Kubernetes Deployment"

                    kubectl apply -f k8s/deployment.yaml

                    echo "Applying Kubernetes Service"

                    kubectl apply -f k8s/service.yaml

                    echo "Waiting for Taskboard deployment"

                    kubectl rollout status deployment/taskboard \
                      --timeout=180s

                    echo "Deployment completed successfully"

                    echo "Checking pods"

                    kubectl get pods -o wide

                    echo "Checking services"

                    kubectl get svc
                '''
            }
        }
    }

    post {

        success {
            echo 'Taskboard CI/CD pipeline completed successfully!'
        }

        failure {
            echo 'Taskboard CI/CD pipeline failed. Check the stage logs.'
        }
    }
}

