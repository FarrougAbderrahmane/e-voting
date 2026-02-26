// E-vote Secure - CI/CD pipeline
// Jenkins only BUILDS and optionally DEPLOYS; it does NOT modify your source code.
// Configure in Jenkins: Pipeline script from SCM -> your repo -> Jenkinsfile

pipeline {
    agent any

    environment {
        // Optional: set in Jenkins credentials or "Manage Jenkins → Environment"
        // EC2_HOST = '63.182.24.24'
        // EC2_USER = 'ec2-user'
        // DEPLOY_ENABLED = 'true'   // set to 'true' to run deploy stage
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build') {
            steps {
                script {
                    // Verify Docker Compose build works (does not modify your code)
                    sh 'docker compose build --no-cache 2>/dev/null || docker-compose build --no-cache'
                }
            }
        }

        // Optional: deploy to EC2. Set DEPLOY_ENABLED=true and add EC2_* env + SSH key credential in Jenkins.
        stage('Deploy to EC2') {
            when {
                expression { return env.DEPLOY_ENABLED == 'true' }
            }
            steps {
                script {
                    def host = env.EC2_HOST ?: '63.182.24.24'
                    def user = env.EC2_USER ?: 'ec2-user'
                    def keyCred = env.EC2_SSH_CREDENTIAL_ID ?: 'ec2-ssh-key'
                    def repoPath = env.EC2_REPO_PATH ?: 'e-voting'

                    sshagent(credentials: [keyCred]) {
                        sh """
                            ssh -o StrictHostKeyChecking=no ${user}@${host} '
                                cd ${repoPath} || exit 1
                                git pull origin main
                                docker compose up -d --build
                            '
                        """
                    }
                }
            }
        }
    }

    post {
        failure {
            echo 'Pipeline failed. Check logs above.'
        }
        success {
            echo 'Build (and deploy if enabled) finished successfully.'
        }
    }
}
