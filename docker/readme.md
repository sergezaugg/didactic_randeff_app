# Docker - Build and Usage 
* Docker command below are to build and use this specific repo and not generally valid for any Docker project
* Install **Docker Desktop** from https://docs.docker.com/   
* Go to root-dir of this repo (relative paths used during build)

## 1. Build image 
```
docker build --no-cache -t didactic-randeff-app:v0.0.0 -f docker/v3/Dockerfile .            
```

## 2. Usage 
### 2.1 Creates container from image and start

```
docker run -d -p 50111:3838 --name randeff-cont-v0-0-0 didactic-randeff-app:v0.0.0
```
### 2.2 Local check/usage in browser 
http://localhost:50111  

### 2.3 Stop container

```
docker stop randeff-cont-v0-0-0
```

## 3. Clean-up
### 3.1 Remove container

```
docker rm -f randeff-cont-v0-0-0
```

### 3.2 Erase image

```
docker rmi didactic-randeff-app:v0.0.0
```

