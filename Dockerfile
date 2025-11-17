# Stage 1: Build the application
# Use a Node image to install dependencies and run the build script
FROM node:20-alpine as builder

WORKDIR /app

# Copy package.json and package-lock.json first to leverage Docker layer caching
COPY package*.json ./

# Install dependencies
RUN npm install

# Copy the rest of the source code
COPY . .

# Run the build command. Vite usually outputs to 'dist'
RUN npm run build

# Stage 2: Serve the application using a lightweight Nginx image
FROM nginx:stable-alpine

# Remove the default Nginx index.html
RUN rm /etc/nginx/conf.d/default.conf

# Copy a custom Nginx configuration (we will create this in the next step)
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Copy the built application files from the builder stage (the 'dist' folder)
COPY --from=builder /app/dist /usr/share/nginx/html

# Expose the port Nginx will listen on
EXPOSE 80

# The default command runs Nginx
CMD ["nginx", "-g", "daemon off;"]