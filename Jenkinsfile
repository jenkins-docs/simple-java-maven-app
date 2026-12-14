
pipeline {
    agent any

    tools {
        jdk 'JAVA'
        maven 'MAVEN'
    }

    environment {
        IMAGE_NAME = 'docker.io/robotics1025/my-javaapp'
    }

    stages {

        stage('Checkout') {
            steps {
                echo '======== Checking source code ========'
                checkout scm
            }
        }
        stage("generate image tag") {
            steps {
                script {
                    env.IMAGE_TAG=new Date().format("yyyyMMddHHmmss",
                        TimeZone.getTimeZone('UTC'))
                }
                echo "Generated image tag: ${env.IMAGE_TAG}"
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
        sh 'chmod +x ./scripts/trivy.sh'
        sh './scripts/trivy.sh "${IMAGE_NAME}:${IMAGE_TAG}"'
    }

    post {
        always {
            archiveArtifacts artifacts: 'trivy-report.html',
                             allowEmptyArchive: true
        }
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
