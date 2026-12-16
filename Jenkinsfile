pipeline {
    agent none

    options {
        skipDefaultCheckout()
    }

    stages {
        stage('Checkout and Tests') {
            agent {
                label 'linux'
            }

            stages {
                stage('Checkout') {
                    steps {
                        deleteDir()
                        checkout scm
                    }
                }
                stage('Check Bash Syntax') {
                    steps {
                        sh 'bash -n count_files.sh'
                    }
                }

                stage('Static Code Analysis') {
                    steps {
                        sh '''
                            shellcheck --version
                            shellcheck count_files.sh \
                                tests/test_count_files.sh \
                                jenkins/scripts/backup-jenkins.sh
                        '''
                    }
                }
                stage('Run Tests') {
                    steps {
                        sh 'bash tests/test_count_files.sh'

                        stash name: 'sources',
                              includes: 'count_files.sh, packaging/**'
                    }
                }
            }

            post {
                cleanup {
                    deleteDir()
                }
            }
        }

        stage('Build Packages') {
            parallel {
                stage('Build RPM') {
                    agent {
                        label 'rpm'
                    }

                    steps {
                        deleteDir()
                        unstash 'sources'

                        sh '''
                            mkdir -p rpmbuild/BUILD
                            mkdir -p rpmbuild/RPMS
                            mkdir -p rpmbuild/SOURCES/count-files-1.0
                            mkdir -p rpmbuild/SPECS
                            mkdir -p rpmbuild/SRPMS

                            cp count_files.sh rpmbuild/SOURCES/count-files-1.0/

                            tar -czf rpmbuild/SOURCES/count-files-1.0.tar.gz \
                                -C rpmbuild/SOURCES count-files-1.0

                            cp packaging/rpm/count-files.spec rpmbuild/SPECS/

                            rpmbuild -ba \
                                --define "_topdir $WORKSPACE/rpmbuild" \
                                rpmbuild/SPECS/count-files.spec
                        '''

                        stash name: 'rpm-package',
                              includes: 'rpmbuild/RPMS/noarch/*.rpm'
                    }

                    post {
                        cleanup {
                            deleteDir()
                        }
                    }
                }

                stage('Build DEB') {
                    agent {
                        label 'deb'
                    }

                    steps {
                        deleteDir()
                        unstash 'sources'

                        sh '''
                            mkdir -p count-files-1.0

                            cp count_files.sh count-files-1.0/
                            cp -r packaging/deb/debian count-files-1.0/

                            cd count-files-1.0
                            dpkg-buildpackage -us -uc
                        '''

                        stash name: 'deb-package',
                              includes: '*.deb'
                    }

                    post {
                        cleanup {
                            deleteDir()
                        }
                    }
                }
            }
        }

        stage('Archive Packages') {
            agent {
                label 'linux'
            }

            steps {
                deleteDir()

                unstash 'rpm-package'
                unstash 'deb-package'

                archiveArtifacts artifacts: 'rpmbuild/RPMS/noarch/*.rpm, *.deb',
                                 fingerprint: true
            }

            post {
                cleanup {
                    deleteDir()
                }
            }
        }
    }

    post {
        success {
            echo 'Pipeline completed successfully!'

            mail to: 'admin@example.test',
                 subject: "SUCCESS: ${env.JOB_NAME} #${env.BUILD_NUMBER}",
                 body: "Pipeline completed successfully.\nBuild URL: ${env.BUILD_URL}"
        }

        failure {
            echo 'Pipeline failed!'

            mail to: 'admin@example.test',
                 subject: "FAILURE: ${env.JOB_NAME} #${env.BUILD_NUMBER}",
                 body: "Pipeline failed.\nBuild URL: ${env.BUILD_URL}"
        }
    }
}
