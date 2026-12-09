FROM rockylinux:9@sha256:03303863808e9cd79f0c58c833db3e5f9cde9f2abe16804a267b05dc54af86e4

RUN . /etc/os-release \
    && test "${VERSION_ID%%.*}" = "9"

RUN dnf install -y dnf-plugins-core epel-release \
    && dnf config-manager --set-enabled crb \
    && dnf install -y \
        bash ca-certificates findutils gcc gcc-c++ geolite2-country git gnupg2 gzip libmaxminddb libmaxminddb-devel \
        libxml2 libxslt make openssl-devel patch pcre-devel pcre2-devel \
        createrepo_c python3 rpm-build rpmdevtools rpm-sign tar unzip which xz zlib-devel \
    && dnf clean all

WORKDIR /workspace
COPY build /usr/local/bin/build-nginx-module
COPY build-geolite2-rpms /usr/local/bin/build-maxmind-geolite2-rpms
COPY create-repository /usr/local/bin/create-nginx-modules-repository
COPY generate-repository-index /usr/local/bin/generate-nginx-modules-repository-index
COPY reuse-geolite2-rpms /usr/local/bin/reuse-maxmind-geolite2-rpms
COPY sign-rpms /usr/local/bin/sign-nginx-module-rpms
COPY modules /workspace/modules
COPY packaging/maxmind-geolite2 /workspace/packaging/maxmind-geolite2

RUN chmod 0755 \
        /usr/local/bin/build-nginx-module \
        /usr/local/bin/build-maxmind-geolite2-rpms \
        /usr/local/bin/create-nginx-modules-repository \
        /usr/local/bin/generate-nginx-modules-repository-index \
        /usr/local/bin/reuse-maxmind-geolite2-rpms \
        /usr/local/bin/sign-nginx-module-rpms \
        /workspace/modules/*/smoke-test.sh

ENTRYPOINT ["/usr/local/bin/build-nginx-module"]
