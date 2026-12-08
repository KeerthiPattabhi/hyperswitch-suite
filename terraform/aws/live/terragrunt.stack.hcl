# =============================================================================
# AWS live layer
# =============================================================================
# Generates the dev environment from terraform/aws/catalog/stacks/dev, pinned
# to the stack/aws/catalog-v0.1.0 tag — the immutable release boundary for the
# whole stack, same grammar as the unit tags the stack itself consumes. The
# `stack` block below renders into terraform/aws/live/dev/<region>/ via
# `terragrunt stack generate` — that generated tree is committed (run it again
# and `git diff` after editing any value here). Bump the ref to roll every
# unit in the stack forward at once.
#
# This is the ONLY file in terraform/aws/live/ that is edited by hand.
#
# `account_id`, `admin_role_arn`, `ami_id` and friends are REPLACE_ME
# placeholders — real values can't be committed (see
# scripts/ci/check-sensitive.sh) and must be filled in out-of-band before
# `terragrunt run-all plan` will succeed. `terragrunt stack generate` itself
# only renders files; it does not evaluate unit inputs.
# =============================================================================

stack "dev" {
  source = "git::https://github.com/KeerthiPattabhi/hyperswitch-suite.git//terraform/aws/catalog/stacks/dev?ref=dev-initial"
  path   = "dev/eu-central-1"

  no_dot_terragrunt_stack = true

  values = {
    env          = "dev"
    region       = "eu-central-1"
    region_code  = "euc1"
    project_name = "hyperswitch"
    account_id   = "254243063876" 
    state_bucket = "paynorama-tfstate-dev"

    # Networking
    vpc_cidr_prefix = "10.10"

    # DNS / TLS
    base_domain = "dev.paynorama.com" 

    # Access
    admin_role_arn     = "arn:aws:iam::254243063876:role/aws-reserved/sso.amazonaws.com/eu-west-1/AWSReservedSSO_AdministratorAccess_d3f9885629a5c61f" 
    admin_access_cidrs = ["49.37.132.102/32"]

    # One image per role, built with the Packer templates (AMIs are regional).
    envoy_ami_id     = "ami-0945b7e964d0f2517"
    squid_ami_id     = "ami-09d6c6574da9849ba"
    locker_ami_id    = "ami-0ae718bd6b13fd3ef"
    jump_host_ami_id = "ami-0d910ef8ba5c7cab9"

    # Envoy ingress domains: map of virtual-host-group => [domains]
    virtual_hosts_domains = {
      api = ["api.dev.paynorama.com"] 
    }

    # Istio host domains (map keys are arbitrary; module reads the values)
    istio_host_domains = {
      dev = ["istio.internal.staging.euc1.dev.paynorama.com"] 
    }

    # Sizing
    db_instance_class            = "db.r5.large"
    db_engine_version            = "17.9"
    global_datastores_enabled    = false
    deletion_protection_enabled  = false
    cache_node_type              = "cache.m6g.large"
    eks_version                  = "1.35"
    eks_instance_types           = ["t3.xlarge"]
    eks_ami_id                   = null
    system_nodes_desired_size    = 1
    generic_compute_desired_size = 2
    generic_compute_min_size     = 1

    envoy_instance_type          = "t3.small"
    squid_instance_type          = "t3.small"
    jump_host_instance_type      = "t3.small"

    # Units not deployed in dev. security-rules would otherwise wait on their outputs.
    enable_kafka       = false
    enable_grafana     = false
    enable_loki        = false
    enable_ratelimiter = false

    hyperswitch_s3_dashboard_themes_bucket_name = "paynorama-dev-dashboard-themes"
    hyperswitch_s3_file_uploads_bucket_name     = "paynorama-dev-file-uploads"
    hyperswitch_s3_dashboard_themes_force_destroy = true   # optional: lets teardown delete the buckets
    hyperswitch_s3_file_uploads_force_destroy     = true
  }
}
