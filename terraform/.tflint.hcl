# TFLint configuration file
# Documentation: https://github.com/terraform-linters/tflint

tflint {
  required_version = ">= 0.55"
}

# General configurations
config {
  # https://github.com/terraform-linters/tflint/blob/master/docs/user-guide/config.md#disabled_by_default
  # Only enable rules specifically enabled in the config or on the command line. All other rules, including defaults, are disabled.
  disabled_by_default = true
}

# AWS plugin configurations
plugin "aws" {
  enabled = true
  version = "0.40.0"
  source  = "github.com/terraform-linters/tflint-ruleset-aws"
  region  = "ap-southeast-1"
}

# https://github.com/terraform-linters/tflint-ruleset-aws/blob/master/docs/rules/aws_security_group_invalid_protocol.md
rule "aws_security_group_invalid_protocol" {
  enabled = true
}

# https://github.com/terraform-linters/tflint-ruleset-terraform/blob/main/docs/rules/terraform_naming_convention.md
rule "terraform_naming_convention" {
  enabled = true
}

# https://github.com/terraform-linters/tflint-ruleset-terraform/blob/main/docs/rules/terraform_unused_declarations.md
rule "terraform_unused_declarations" {
  enabled = true
}

# https://github.com/terraform-linters/tflint-ruleset-terraform/blob/main/docs/rules/terraform_unused_required_providers.md
rule "terraform_unused_required_providers" {
  enabled = true
}