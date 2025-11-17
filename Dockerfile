# Stage 1: Build Vite React App
FROM node:18-alpine AS build
WORKDIR /app

COPY package*.json ./
RUN npm install
COPY . .
RUN npm run build   # produces dist/

# Stage 2: Prepare Tomcat
FROM tomcat:9.0-jdk17

# Remove default ROOT app
RUN rm -rf /usr/local/tomcat/webapps/ROOT

# Create ROOT.war from Vite dist folder
RUN mkdir -p /tmp/ROOT
COPY --from=build /app/dist /tmp/ROOT

# Package dist/ → ROOT.war
RUN cd /tmp && jar -cvf ROOT.war ROOT

# Copy ROOT.war to Tomcat
COPY --from=build /app/dist /usr/local/tomcat/webapps/ROOT/

EXPOSE 8080
CMD ["catalina.sh", "run"]
