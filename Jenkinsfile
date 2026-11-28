pipeline {
    agent any

    options {
        timestamps()
    }

    environment {
        AWS_REGION      = 'ap-south-1'
        ECR_REPOSITORY  = 'cloudops-dashboard-repository'
        APP_EC2_HOST    = '10.0.1.57'
        IMAGE_TAG       = "${BUILD_NUMBER}"
    }

    stages {

        stage('Checkout') {
            steps {
                echo 'Checking out the application source code!!!!'
                checkout scm
            }
        }

    
        stage('Test') {
          steps {
            echo 'Running application tests'

            sh '''
             docker run --rm \
             -v "$WORKSPACE:/app" \
             -w /app \
             -e PYTHONPATH=/app \
             python:3.12-slim \
             sh -c "pip install --no-cache-dir -r requirements.txt pytest && python -m pytest -q tests"
            '''
          }
    }


        stage('Build Docker Image') {
            steps {
                script {
                    env.AWS_ACCOUNT_ID = sh(
                        script: "aws sts get-caller-identity --query Account --output text",
                        returnStdout: true
                    ).trim()

                    env.ECR_REGISTRY = "${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"

                    env.ECR_IMAGE = "${ECR_REGISTRY}/${ECR_REPOSITORY}"
                    env.IMAGE_URI = "${ECR_IMAGE}:${IMAGE_TAG}"
                }

                sh '''
                    docker build -t $IMAGE_URI .
                    docker tag $IMAGE_URI $ECR_IMAGE:latest
                '''
            }
        }

        stage('Push to ECR') {
            steps {
                sh '''
                    aws ecr get-login-password --region $AWS_REGION \
                    | docker login --username AWS --password-stdin $ECR_REGISTRY

                    docker push $IMAGE_URI
                    docker push $ECR_IMAGE:latest
                '''
            }
        }

        stage('Deploy to Application EC2') {
            steps {
                withCredentials([
                 sshUserPrivateKey(
                  credentialsId: 'app-ec2-private-key',
                  keyFileVariable: 'SSH_KEY',
                  usernameVariable: 'SSH_USER'
                    )
                ]) {
                    sh '''
                        chmod 400 "$SSH_KEY"

                        aws ecr get-login-password --region $AWS_REGION \
                        | ssh -o StrictHostKeyChecking=no \
                            -i "$SSH_KEY" \
                            $SSH_USER@$APP_EC2_HOST \
                            "sudo docker login --username AWS --password-stdin $ECR_REGISTRY"

                        ssh -o StrictHostKeyChecking=no \
                            -i "$SSH_KEY" \
                            $SSH_USER@$APP_EC2_HOST \
                            "sudo docker pull $IMAGE_URI &&
                             (sudo docker rm -f cloudops-app || true) &&
                             sudo docker run -d \
                             --name cloudops-app \
                             --restart unless-stopped \
                             -p 80:5000 \
                             $IMAGE_URI"
                    '''
                }
            }
        }
    }

    post {
        success {
            echo 'CloudOps Dashboard deployed successfully!!!!'
        }

        failure {
            echo 'Pipeline failed. Please check the Jenkins console output.'
        }

        always {
            echo 'Pipeline execution completed.'
        }
    }
}
