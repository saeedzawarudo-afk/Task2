pipeline {
  agent any
  options { timestamps() }
  triggers { pollSCM('H/2 * * * *') }
  environment { APP_IMAGE = "task2/node-app:${BUILD_NUMBER}" }
  stages {
    stage('Checkout') { steps { checkout scm } }
    stage('Build (Docker)') { steps { sh 'set -euxo pipefail; docker build -t "$APP_IMAGE" .' } }
    stage('Test') { steps { sh 'set -euxo pipefail; docker run --rm "$APP_IMAGE" npm test --silent' } }
    stage('Deploy') {
      steps { sh 'set -euxo pipefail; docker rm -f task2_app || true; docker run -d --name task2_app -p 3000:3000 "$APP_IMAGE"' }
    }
  }
  post {
    always { archiveArtifacts artifacts: "**/*.md", onlyIfSuccessful: false }
  }
}
