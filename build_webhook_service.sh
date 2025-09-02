export image_name='asia-south1-docker.pkg.dev/ecom-review-app/webhook-service/dev/webhook_service_migrate'
export container_name=webhook_service
docker build -t $image_name -f Dockerfile.webhook_service .
#docker stop $container_name; docker rm $container_name; docker run -d --name $container_name -p 8081:8081 $image_name
#docker run -d --name chat_backend chat_backend tail -f /dev/null
docker push $image_name


