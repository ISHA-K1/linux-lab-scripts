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
                        script {
                            env.PACKAGE_VERSION = "1.0.${env.BUILD_NUMBER}"
                            echo "Package version: ${env.PACKAGE_VERSION}"

                            env.RELEASE_COMMIT = sh(
                                script: 'git rev-parse HEAD',
                                returnStdout: true
                            ).trim()
                        }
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
                            mkdir -p rpmbuild/SOURCES/count-files-${PACKAGE_VERSION}
                            mkdir -p rpmbuild/SPECS
                            mkdir -p rpmbuild/SRPMS

                            cp count_files.sh rpmbuild/SOURCES/count-files-${PACKAGE_VERSION}/

                            tar -czf rpmbuild/SOURCES/count-files-${PACKAGE_VERSION}.tar.gz \
                                -C rpmbuild/SOURCES count-files-${PACKAGE_VERSION}

                            cp packaging/rpm/count-files.spec rpmbuild/SPECS/

                            sed -i "s/^Version:.*/Version:        ${PACKAGE_VERSION}/"                                 rpmbuild/SPECS/count-files.spec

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
                            mkdir -p count-files-${PACKAGE_VERSION}

                            cp count_files.sh count-files-${PACKAGE_VERSION}/
                            cp -r packaging/deb/debian count-files-${PACKAGE_VERSION}/

                            cd count-files-${PACKAGE_VERSION}

                            sed -i "1s/(1.0)/(${PACKAGE_VERSION})/" debian/changelog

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

        stage('Test RPM Installation') {
            agent { label 'rpm' }

            steps {
                deleteDir()
                unstash 'rpm-package'

                sh '''
                    sudo -n rpm -ivh rpmbuild/RPMS/noarch/*.rpm

                    rpm -q count-files

                    count-files /etc conf

                    sudo -n rpm -e count-files

                    echo "RPM installation test completed successfully"
                '''
            }

            post {
                cleanup {
                    sh '''
                        if rpm -q count-files >/dev/null 2>&1; then
                            sudo -n rpm -e count-files
                        fi
                    '''
                    deleteDir()
                }
            }
        }

        stage('Test DEB Installation') {
            agent { label 'deb' }

            steps {
                deleteDir()
                unstash 'deb-package'

                sh '''
                    sudo -n dpkg -i ./*.deb

                    dpkg -s count-files

                    count_files.sh /etc conf

                    sudo -n dpkg -r count-files

                    echo "DEB installation test completed successfully"
                '''
            }

            post {
                cleanup {
                    sh '''
                        if dpkg-query -W count-files >/dev/null 2>&1; then
                            sudo -n dpkg --purge count-files
                        fi
                    '''
                    deleteDir()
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

        stage('Publish Packages') {
            agent {
                label 'linux'
            }

            steps {
                deleteDir()

                unstash 'rpm-package'
                unstash 'deb-package'

                withCredentials([
                    string(
                        credentialsId: 'github-release-token',
                        variable: 'GH_TOKEN'
                    )
                ]) {
                    sh '''
                        RELEASE_TAG="jenkins-v${PACKAGE_VERSION}"

                        gh release create "$RELEASE_TAG" \
                            rpmbuild/RPMS/noarch/*.rpm \
                            ./*.deb \
                            --repo ISHA-K1/linux-lab-scripts \
                            --target "$RELEASE_COMMIT" \
                            --title "Jenkins Release ${PACKAGE_VERSION}" \
                            --notes "Version ${PACKAGE_VERSION}, Jenkins build #${BUILD_NUMBER}." \
                            --prerelease
                    '''
                }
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
