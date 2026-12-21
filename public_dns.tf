resource "aws_route53_record" "public_app" {
  zone_id = data.terraform_remote_state.persistent.outputs.public_hosted_zone_id

  name = "calebcloudshopdemo.co.uk"
  type = "A"

  alias {
    name                   = aws_lb.public.dns_name
    zone_id                = aws_lb.public.zone_id
    evaluate_target_health = true
  }
}