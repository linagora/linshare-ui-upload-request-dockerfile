FROM httpd:2.4

LABEL maintainer="linshare@linagora.com"

ARG VERSION="7.0.0-SNAPSHOT"
ARG CHANNEL="snapshots"

ENV LINSHARE_VERSION=$VERSION
ENV LS_SECURE_COOKIE=TRUE
ENV BASE_URL=linshare

RUN apt-get update && apt-get install wget bzip2 -y && apt-get clean && \
rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

# Since 7.0, linshare-ui-upload-request is the new interface only, served at /
RUN URL="https://nexus.linagora.com/service/local/artifact/maven/content?r=linshare-${CHANNEL}&g=org.linagora.linshare&a=linshare-ui-upload-request&v=${VERSION}"; \
wget --progress=bar:force:noscroll \
 -O ui-upload-request.tar.bz2 "${URL}&p=tar.bz2" && \
wget --progress=bar:force:noscroll \
 -O ui-upload-request.tar.bz2.sha1 "${URL}&p=tar.bz2.sha1" && \
sed -i 's#^\(.*\)#\1\tui-upload-request.tar.bz2#' ui-upload-request.tar.bz2.sha1 && \
sha1sum -c ui-upload-request.tar.bz2.sha1 --quiet && rm -f ui-upload-request.tar.bz2.sha1 && \
tar -jxf ui-upload-request.tar.bz2 -C /usr/local/apache2/htdocs && \
rm -f ui-upload-request.tar.bz2 && \
chown -R www-data:www-data /usr/local/apache2/htdocs/linshare-ui-upload-request

COPY ./httpd.extra.conf /usr/local/apache2/conf/extra/httpd.extra.conf
RUN cat /usr/local/apache2/conf/extra/httpd.extra.conf >> /usr/local/apache2/conf/httpd.conf

COPY ./linshare-ui-upload-request.conf /usr/local/apache2/conf/extra/linshare-ui-upload-request.conf

RUN sed -i 's/Listen 80/Listen 8080/' /usr/local/apache2/conf/httpd.conf && \
    mkdir -p /usr/local/apache2/logs && \
    chown -R www-data:www-data /usr/local/apache2/logs /usr/local/apache2/conf /usr/local/apache2/htdocs

USER www-data

EXPOSE 8080