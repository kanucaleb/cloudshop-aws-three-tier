# ==========================================
# Public Route 53 Hosted Zone
# ==========================================

resource "aws_route53_zone" "public" {
  name    = "calebcloudshopdemo.co.uk"
  comment = "Persistent public DNS zone for CloudShop"

  lifecycle {
    prevent_destroy = true
  }

  tags = {
    Name    = "cloudshop-public-zone"
    Project = "CloudShop"
  }
}

# ==========================================
# Root Domain ACM Certificate Validation
# ==========================================

resource "aws_route53_record" "acm_validation" {
  zone_id = aws_route53_zone.public.zone_id

  name = "_ec3d2dc6925ac1162e77f1380657907d.calebcloudshopdemo.co.uk."
  type = "CNAME"
  ttl  = 300

  records = [
    "_6ed34f710df95fa3b2c8225b64683e78.wzccmgtwzk.acm-validations.aws."
  ]

  lifecycle {
    prevent_destroy = true
  }
}

# ==========================================
# WWW ACM Certificate Validation
# ==========================================

resource "aws_route53_record" "acm_validation_www" {
  zone_id = aws_route53_zone.public.zone_id

  name = "_7f335003ad3e86fe717d800d790a4cd5.www.calebcloudshopdemo.co.uk."
  type = "CNAME"
  ttl  = 300

  records = [
    "_84881ba44d0787efa36fad969b453996.wzccmgtwzk.acm-validations.aws."
  ]
}