pipeline{
    agent any
    stages{
        stage("checkout"){
            steps{
                echo "========checking source code========"
                checkout scm
            }
            
        }
        stage("build"){
            steps{
                echo "========building the application========"
                sh "mvn clean package"
            }
        }
        stage("test"){
            steps{
                echo "========testing the application========"
                sh "mvn test"
            }
        }
    }
    // post{
    //     always{
    //         echo "========always========"
    //     }
    //     success{
    //         echo "========pipeline executed successfully ========"
    //     }
    //     failure{
    //         echo "========pipeline execution failed========"
    //     }
    // }
}