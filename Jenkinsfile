def deployRelease() {
    sh(label: 'Check deployment target', script: '''
        : "${FLYWAY_URL:?Set the PostgreSQL URL for this environment}"
        if [ "$(git rev-parse HEAD)" != "$RELEASE_COMMIT" ]; then
            echo 'The checkout no longer matches the deployment commit' >&2
            exit 1
        fi
        command -v flyway >/dev/null || { echo 'Install Flyway on the deployment agent' >&2; exit 1; }
    ''')
    sh(label: 'Prepare files and install Python dependencies', script: 'bash deploy/runtime.sh prepare ssh')

    withCredentials([usernamePassword(
        credentialsId: 'roadmap-prod-postgres',
        usernameVariable: 'FLYWAY_USER',
        passwordVariable: 'FLYWAY_PASSWORD'
    )]) {
        sh(label: 'Apply PostgreSQL migrations', script: '''
            set +x
            flyway -locations=filesystem:postgres/migrations -defaultSchema=de90_roadmap_deploy -validateMigrationNaming=true migrate
        ''')
    }

    sh(label: 'Make the release available to Airflow', script: 'bash deploy/runtime.sh activate ssh')
}

pipeline {
    agent { label 'roadmap-homeserver' }

    options {
        skipDefaultCheckout()
        disableConcurrentBuilds()
        disableRestartFromStage()
    }

    parameters {
        booleanParam(name: 'PROMOTE_TO_HOME_SERVER', defaultValue: false,
            description: 'Request approval to deploy the checked-out commit to the home server.')
    }

    stages {
        stage('Checkout') {
            steps {
                deleteDir()
                checkout scm
                script {
                    env.RELEASE_COMMIT = sh(script: 'git rev-parse HEAD', returnStdout: true).trim()
                }
            }
        }

        stage('Approve homeserver deployment') {
            when { expression { params.PROMOTE_TO_HOME_SERVER == true } }
            steps {
                timeout(time: 2, unit: 'HOURS') {
                    input id: 'home-server',
                          message: "Approve deploying ${env.RELEASE_COMMIT} to the home server?",
                          ok: 'Deploy to home server'
                }
            }
        }

        stage('Deploy to home server') {
            when { expression { params.PROMOTE_TO_HOME_SERVER == true } }
            steps {
                script {
                    withEnv(["DEPLOY_ROOT=${env.PROD_DEPLOY_ROOT ?: ''}", "FLYWAY_URL=${env.PROD_FLYWAY_URL ?: ''}"]) {
                        withCredentials([file(credentialsId: 'roadmap-prod-known-hosts', variable: 'DEPLOY_KNOWN_HOSTS')]) {
                            sshagent(credentials: ['roadmap-prod-ssh']) {
                                deployRelease()
                            }
                        }
                    }
                }
            }
        }
    }
}
