def deployRelease(String transport, String postgresCredential) {
    sh(label: 'Check deployment target', script: '''
        : "${FLYWAY_URL:?Set the PostgreSQL URL for this environment}"
        if [ "$(git rev-parse HEAD)" != "$RELEASE_COMMIT" ]; then
            echo 'The checkout no longer matches the deployment commit' >&2
            exit 1
        fi
        command -v flyway >/dev/null || { echo 'Install Flyway on the deployment agent' >&2; exit 1; }
    ''')
    sh(label: 'Prepare files and install Python dependencies', script: "bash deploy/runtime.sh prepare ${transport}")

    withCredentials([usernamePassword(
        credentialsId: postgresCredential,
        usernameVariable: 'FLYWAY_USER',
        passwordVariable: 'FLYWAY_PASSWORD'
    )]) {
        sh(label: 'Apply PostgreSQL migrations', script: '''
            set +x
            flyway -locations=filesystem:postgres/migrations -defaultSchema=de90_roadmap_deploy -validateMigrationNaming=true migrate
        ''')
    }

    sh(label: 'Make the release available to Airflow', script: "bash deploy/runtime.sh activate ${transport}")
}

pipeline {
    agent { label 'roadmap-deploy' }

    options {
        skipDefaultCheckout()
        disableConcurrentBuilds()
        disableRestartFromStage()
    }

    parameters {
        booleanParam(name: 'DEV_POSTGRES_ONLY', defaultValue: false,
            description: 'Start the Compose PostgreSQL service on the dev agent without running migrations or deploying to the home server.')
        booleanParam(name: 'PROMOTE_TO_HOME_SERVER', defaultValue: false,
            description: 'Deploy to dev first, then wait for approval before deploying the same commit to the home server.')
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

        stage('Start dev PostgreSQL') {
            when { expression { params.DEV_POSTGRES_ONLY == true } }
            steps {
                script {
                    if (params.PROMOTE_TO_HOME_SERVER) {
                        error('Select either DEV_POSTGRES_ONLY or PROMOTE_TO_HOME_SERVER, not both.')
                    }
                }
                withCredentials([usernamePassword(
                    credentialsId: 'roadmap-dev-postgres',
                    usernameVariable: 'ROADMAP_POSTGRES_USER',
                    passwordVariable: 'DEV_POSTGRES_PASSWORD'
                )]) {
                    sh(label: 'Start PostgreSQL only', script: 'bash deploy/dev-postgres.sh')
                }
            }
        }

        stage('Deploy to local dev') {
            when { expression { params.DEV_POSTGRES_ONLY != true } }
            steps {
                script {
                    withEnv(["DEPLOY_ROOT=${env.DEV_DEPLOY_ROOT ?: ''}", "FLYWAY_URL=${env.DEV_FLYWAY_URL ?: ''}"]) {
                        deployRelease('local', 'roadmap-dev-postgres')
                    }
                }
            }
        }

        stage('Approve tested commit') {
            when { expression { params.PROMOTE_TO_HOME_SERVER == true && params.DEV_POSTGRES_ONLY != true } }
            steps {
                timeout(time: 2, unit: 'HOURS') {
                    input id: 'home-server',
                          message: "Have you tested ${env.RELEASE_COMMIT} in dev? Approve deploying it to the home server.",
                          ok: 'Deploy to home server'
                }
            }
        }

        stage('Deploy to home server') {
            when { expression { params.PROMOTE_TO_HOME_SERVER == true && params.DEV_POSTGRES_ONLY != true } }
            steps {
                sh(label: 'Check separate production database', script: '''
                    : "${PROD_FLYWAY_URL:?Set the home-server PostgreSQL URL}"
                    if [ "$DEV_FLYWAY_URL" = "$PROD_FLYWAY_URL" ]; then
                        echo 'Dev and production must use separate databases' >&2
                        exit 1
                    fi
                ''')
                script {
                    withEnv(["DEPLOY_ROOT=${env.PROD_DEPLOY_ROOT ?: ''}", "FLYWAY_URL=${env.PROD_FLYWAY_URL}"]) {
                        withCredentials([file(credentialsId: 'roadmap-prod-known-hosts', variable: 'DEPLOY_KNOWN_HOSTS')]) {
                            sshagent(credentials: ['roadmap-prod-ssh']) {
                                deployRelease('ssh', 'roadmap-prod-postgres')
                            }
                        }
                    }
                }
            }
        }
    }
}
