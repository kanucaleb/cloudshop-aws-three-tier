
# ============================================================
# CLOUDSHOP - ACM SSL/TLS CERTIFICATE
# Existing Amazon-issued certificate
# Region: eu-west-2
# ============================================================

resource "aws_acm_certificate" "cloudshop_managed" {

  domain_name = "calebcloudshopdemo.co.uk"

  subject_alternative_names = [
    "www.calebcloudshopdemo.co.uk"
  ]

  validation_method = "DNS"

  key_algorithm = "RSA_2048"

  options {
    certificate_transparency_logging_preference = "ENABLED"
  }

  lifecycle {
    prevent_destroy = true

    ignore_changes = [
      options
    ]
  }
}
