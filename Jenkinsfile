pipeline {
    agent {
        label 'linux'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Check Bash Syntax') {
            steps {
                sh 'bash -n count_files.sh'
            }
        }

        stage('Run Tests') {
            steps {
                sh 'bash tests/test_count_files.sh'
            }
        }

        stage('Build RPM') {
            steps {
                sh '''
                    mkdir -p rpmbuild/{BUILD,RPMS,SOURCES,SPECS,SRPMS}
                    mkdir -p rpmbuild/SOURCES/count-files-1.0

                    cp count_files.sh rpmbuild/SOURCES/count-files-1.0/

                    tar -czf rpmbuild/SOURCES/count-files-1.0.tar.gz \
                        -C rpmbuild/SOURCES count-files-1.0

                    cp packaging/rpm/count-files.spec rpmbuild/SPECS/

                    rpmbuild -ba \
                        --define "_topdir $WORKSPACE/rpmbuild" \
                        rpmbuild/SPECS/count-files.spec
                '''.replace('mkdir -p rpmbuild/{BUILD,RPMS,SOURCES,SPECS,SRPMS}',
                    'mkdir -p rpmbuild/BUILD rpmbuild/RPMS rpmbuild/SOURCES rpmbuild/SPECS rpmbuild/SRPMS')
            }
        }

        stage('Build DEB') {
            steps {
                sh '''
                    mkdir -p count-files-1.0

                    cp count_files.sh count-files-1.0/
                    cp -r packaging/deb/debian count-files-1.0/

                    cd count-files-1.0
                    dpkg-buildpackage -us -uc
                '''
            }
        }

        stage('Archive Packages') {
            steps {
                archiveArtifacts artifacts: 'rpmbuild/RPMS/noarch/*.rpm, *.deb',
                                 fingerprint: true
            }
        }
    }

    options {
        skipDefaultCheckout()
    }

    post {
        success {
            echo 'Pipeline completed successfully!'
        }

        failure {
            echo 'Pipeline failed!'
        }

        cleanup {
            deleteDir()
        }
    }
}
