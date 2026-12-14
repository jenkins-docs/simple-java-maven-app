
pipeline {
    agent any

    tools {
        jdk 'jdk-21'
        maven 'maven-3.9.9'
    }

    environment {
        IMAGE_NAME = 'docker.io/robotics1025/my-javaapp'
        IMAGE_TAG = '1.0'
    }

    stages {

        stage('Checkout') {
            steps {
                echo '======== Checking source code ========'
                checkout scm
            }
        }

        stage('Build') {
            steps {
                echo '======== Building the application ========'
                sh 'mvn -B clean package'
            }
        }

        stage('Test') {
            steps {
                echo '======== Testing the application ========'
                sh 'mvn -B test'
            }
            post {
                always {
                    junit allowEmptyResults: false,
                          testResults: 'target/surefire-reports/*.xml'
                }
            }
        }

        stage('Containerize') {
            steps {
                echo '======== Building container image ========'
                sh 'podman build -t ${IMAGE_NAME}:${IMAGE_TAG} -f Containerfile .'
            }
        }

        stage('Security Scan') {
            steps {
                echo '======== Scanning container image with Trivy ========'
                sh '''
                    trivy image \
                        --exit-code 1 \
                        --severity HIGH,CRITICAL \
                        ${IMAGE_NAME}:${IMAGE_TAG}
                '''
            }
        }

        stage('Push to Docker Hub') {
            steps {
                echo '======== Pushing image to Docker Hub ========'

                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-credentials',
                        usernameVariable: 'DOCKER_USER',
                        passwordVariable: 'DOCKER_TOKEN'
                    )
                ]) {
                    sh '''
                        printf '%s' "$DOCKER_TOKEN" | podman login docker.io \
                            --username "$DOCKER_USER" \
                            --password-stdin

                        podman push ${IMAGE_NAME}:${IMAGE_TAG}

                        podman logout docker.io
                    '''
                }
            }
        }
    }

    post {
        always {
            echo '======== Pipeline execution finished ========'
        }

        success {
            echo '======== Pipeline executed successfully! ========'
        }

        failure {
            echo '======== Pipeline execution failed! ========'
        }
    }
}
