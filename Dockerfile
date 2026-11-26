FROM tomcat:9.0-jdk17-temurin
COPY ROOT/ /usr/local/tomcat/webapps/ROOT/
EXPOSE 8080
