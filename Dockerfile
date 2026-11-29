FROM httpd:2.4

LABEL maintainer="linshare@linagora.com"

ARG VERSION="6.5.5"
ARG CHANNEL="releases"
# The new UI is only published to the snapshots repo (no release builds yet)
ARG NEW_UI_VERSION="6.5.4-SNAPSHOT"
ARG NEW_UI_CHANNEL="snapshots"

ENV LINSHARE_VERSION=$VERSION
ENV LS_SECURE_COOKIE=TRUE
ENV BASE_URL=linshare

RUN apt-get update && apt-get install wget bzip2 -y && apt-get clean && \
rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

RUN URL="https://nexus.linagora.com/service/local/artifact/maven/content?r=linshare-${CHANNEL}&g=org.linagora.linshare&a=linshare-ui-upload-request&v=${VERSION}"; \
wget --progress=bar:force:noscroll \
 -O ui-upload-request.tar.bz2 "${URL}&p=tar.bz2" && \
wget --progress=bar:force:noscroll \
 -O ui-upload-request.tar.bz2.sha1 "${URL}&p=tar.bz2.sha1" && \
sed -i 's#^\(.*\)#\1\tui-upload-request.tar.bz2#' ui-upload-request.tar.bz2.sha1 && \
sha1sum -c ui-upload-request.tar.bz2.sha1 --quiet && rm -f ui-upload-request.tar.bz2.sha1

RUN tar -jxf ui-upload-request.tar.bz2 -C /usr/local/apache2/htdocs && \
rm -f ui-upload-request.tar.bz2

RUN NEW_URL="https://nexus.linagora.com/service/local/artifact/maven/content?r=linshare-${NEW_UI_CHANNEL}&g=org.linagora.linshare&a=linshare-new-ui-upload-request&v=${NEW_UI_VERSION}"; \
wget --progress=bar:force:noscroll \
 -O new-ui-upload-request.tar.bz2 "${NEW_URL}&p=tar.bz2" && \
wget --progress=bar:force:noscroll \
 -O new-ui-upload-request.tar.bz2.sha1 "${NEW_URL}&p=tar.bz2.sha1" && \
sed -i 's#^\(.*\)#\1\tnew-ui-upload-request.tar.bz2#' new-ui-upload-request.tar.bz2.sha1 && \
sha1sum -c new-ui-upload-request.tar.bz2.sha1 --quiet && rm -f new-ui-upload-request.tar.bz2.sha1 && \
tar -jxf new-ui-upload-request.tar.bz2 -C /usr/local/apache2/htdocs/linshare-ui-upload-request && \
mv /usr/local/apache2/htdocs/linshare-ui-upload-request/linshare-new-ui-upload-request /usr/local/apache2/htdocs/linshare-ui-upload-request/new && \
rm -f new-ui-upload-request.tar.bz2 && \
chown -R www-data:www-data /usr/local/apache2/htdocs/linshare-ui-upload-request

COPY ./httpd.extra.conf /usr/local/apache2/conf/extra/httpd.extra.conf
RUN cat /usr/local/apache2/conf/extra/httpd.extra.conf >> /usr/local/apache2/conf/httpd.conf

COPY ./linshare-ui-upload-request.conf /usr/local/apache2/conf/extra/linshare-ui-upload-request.conf

RUN sed -i 's/Listen 80/Listen 8080/' /usr/local/apache2/conf/httpd.conf && \
    mkdir -p /usr/local/apache2/logs && \
    chown -R www-data:www-data /usr/local/apache2/logs /usr/local/apache2/conf /usr/local/apache2/htdocs

USER www-data

EXPOSE 8080