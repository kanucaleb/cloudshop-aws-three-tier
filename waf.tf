# ==========================================
# CloudShop AWS Web Application Firewall
# ==========================================

resource "aws_wafv2_web_acl" "cloudshop" {
  name        = "cloudshop-tf-web-acl"
  description = "Application-layer protection for CloudShop"
  scope       = "REGIONAL"

  default_action {
    allow {}
  }

  # Safe verification rule for controlled testing
  rule {
    name     = "CloudShopVerificationRule"
    priority = 0

    action {
      block {}
    }

    statement {
      byte_match_statement {
        search_string         = "block-test"
        positional_constraint = "EXACTLY"

        field_to_match {
          single_header {
            name = "x-cloudshop-waf-test"
          }
        }

        text_transformation {
          priority = 0
          type     = "NONE"
        }
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "CloudShopVerificationRule"
      sampled_requests_enabled   = false
    }
  }

  # Rate-based request monitoring
  rule {
    name     = "CloudShopRateLimit"
    priority = 10

    action {
      count {}
    }

    statement {
      rate_based_statement {
        limit                 = 1000
        aggregate_key_type    = "IP"
        evaluation_window_sec = 300
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "CloudShopRateLimit"
      sampled_requests_enabled   = false
    }
  }

  # AWS managed security rule groups
  dynamic "rule" {
    for_each = {
      AWSManagedRulesCommonRuleSet         = 20
      AWSManagedRulesKnownBadInputsRuleSet = 30
      AWSManagedRulesSQLiRuleSet           = 40
    }

    content {
      name     = rule.key
      priority = rule.value

      override_action {
        count {}
      }

      statement {
        managed_rule_group_statement {
          name        = rule.key
          vendor_name = "AWS"
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = rule.key
        sampled_requests_enabled   = false
      }
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "CloudShopWebACL"
    sampled_requests_enabled   = false
  }

  tags = {
    Name = "cloudshop-tf-web-acl"
  }
}

# Associate WAF with the public Application Load Balancer
resource "aws_wafv2_web_acl_association" "public_alb" {
  resource_arn = aws_lb.public.arn
  web_acl_arn  = aws_wafv2_web_acl.cloudshop.arn
}