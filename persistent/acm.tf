resource "aws_acm_certificate" "cloudshop" {
  domain_name       = "calebcloudshopdemo.co.uk"
  validation_method = "DNS"

  lifecycle {
    prevent_destroy       = true
    create_before_destroy = true
  }

  tags = {
    Name = "cloudshop-terraform-acm"
  }
}
