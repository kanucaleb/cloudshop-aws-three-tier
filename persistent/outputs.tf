output "acm_certificate_arn" {
  description = "ARN of the persistent CloudShop ACM certificate"
  value       = aws_acm_certificate.cloudshop.arn
}

output "cognito_user_pool_arn" {
  description = "ARN of the CloudShop Cognito user pool"
  value       = aws_cognito_user_pool.cloudshop.arn
}

output "cognito_user_pool_id" {
  description = "ID of the CloudShop Cognito user pool"
  value       = aws_cognito_user_pool.cloudshop.id
}

output "cognito_client_id" {
  description = "ID of the CloudShop Cognito application client"
  value       = aws_cognito_user_pool_client.cloudshop.id
}

output "cognito_domain" {
  description = "Domain prefix of the CloudShop Cognito hosted UI"
  value       = aws_cognito_user_pool_domain.cloudshop.domain
}
output "public_hosted_zone_id" {
  description = "ID of the persistent CloudShop public hosted zone"
  value       = aws_route53_zone.public.zone_id
}

output "public_nameservers" {
  description = "Authoritative nameservers for the CloudShop domain"
  value       = aws_route53_zone.public.name_servers
}