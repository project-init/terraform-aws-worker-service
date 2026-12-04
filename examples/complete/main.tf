module "worker" {
  source = "project-init/worker-service/aws"
  # Project Init recommends pinning every module to a specific version
  # version = "vX.X.X"
}

# A worker with a sidecar: the main container shares a volume with it, reaches it on localhost, and starts only once
# its health check passes.
module "worker_with_sidecar" {
  source = "project-init/worker-service/aws"
  # version = "vX.X.X"

  environment      = "staging"
  ecs_cluster_arn  = "arn:aws:ecs:us-east-1:123456789012:cluster/staging-ecs-cluster"
  ecs_cluster_name = "staging-ecs-cluster"
  worker_name      = "worker"
  service_name     = "example"
  subnets          = ["subnet-1", "subnet-2"]
  security_groups  = []
  vpc_id           = "vpc-id"
  image            = "example/worker:v1.0.0"

  volumes      = [{ name = "shared" }]
  mount_points = [{ source_volume = "shared", container_path = "/shared" }]

  sidecars = [{
    name         = "collector"
    image        = "example/collector:v1.0.0"
    command      = ["--config=/etc/collector.yaml"]
    mount_points = [{ source_volume = "shared", container_path = "/shared" }]
    health_check = { command = ["CMD", "/collector", "healthcheck"] }
  }]

  container_dependencies = [{ container_name = "collector", condition = "HEALTHY" }]
}
