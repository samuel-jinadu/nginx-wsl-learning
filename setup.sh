#!/bin/bash
sudo cp -b /etc/nginx/nginx.conf /etc/nginx/nginx.conf.backup # backing up old config
sudo cp nginx.conf /etc/nginx/nginx.conf # copying new config
sudo cp -r sites-available/* /etc/nginx/sites-available/ # copying site definitions
sudo ln -sf /etc/nginx/sites-available/* /etc/nginx/sites-enabled/ # making symlinks for sites
sudo nginx -t # testing config

echo "Files copied successfully."
echo "To start NGINX: sudo service nginx start"
echo "To reload NGINX: sudo nginx -s reload"
