#conda activate chat-backend-env
#conda env export > env.yml
# export image_name="dev/chat-backend-v1"
export image_name="admin-backend/main/analytics"
docker build -t asia-south1-docker.pkg.dev/ecom-review-app/$image_name -f Dockerfile.analytics .
#docker stop chat_backend; docker rm chat_backend; docker run -d --name chat_backend -p 9999:8081 chat_backend
#docker push asia-south1-docker.pkg.dev/ecom-review-app/shopify-app-container/shopify-app
#docker run -d --name chat_backend chat_backend tail -f /dev/null
docker push asia-south1-docker.pkg.dev/ecom-review-app/$image_name


