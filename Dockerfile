FROM ossrs/srs:latest

# Copy our custom frontend player into the default SRS HTTP server root.
# SRS will automatically serve this file on port 8080 when someone visits the root URL.
COPY public/ /usr/local/srs/objs/nginx/html/