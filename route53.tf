resource "aws_route53_zone" "internal" {
  name = "cloudshop.internal"

  vpc {
    vpc_id = aws_vpc.cloudshop_vpc.id
  }

  tags = {
    Name = "cloudshop-internal-zone"
  }
}

resource "aws_route53_record" "app" {
  zone_id = aws_route53_zone.internal.zone_id
  name    = "api.cloudshop.internal"
  type    = "A"

  alias {
    name                   = aws_lb.internal.dns_name
    zone_id                = aws_lb.internal.zone_id
    evaluate_target_health = true
  }
}
