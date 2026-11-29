FROM tomcat:10.1-jdk17

# Xóa các ứng dụng mặc định của Tomcat
RUN rm -rf /usr/local/tomcat/webapps/*

# Đổi tên TECHSHOP.war thành ROOT.war để chạy ở đường dẫn gốc /
COPY dist/tech_shop.war /usr/local/tomcat/webapps/ROOT.war

EXPOSE 8080
CMD ["catalina.sh", "run"]