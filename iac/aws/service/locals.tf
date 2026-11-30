
locals {
  private_subnet_ids = data.aws_subnets.private.ids
  public_subnet_ids  = data.aws_subnets.public.ids

  container_address = "docker.io/${var.dockerhub_org}/${var.dockerhub_repo}:${var.image_tag}"
}
