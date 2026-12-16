terraform {
  backend "s3" {
    bucket                      = "fchamoun-opentofu-states"
    key                         = "cloudflare/ad_block/terraform.tfstate"
    region                      = "fr-par"
    endpoints = {
      s3 = "https://s3.fr-par.scw.cloud"
    }
    skip_credentials_validation = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    skip_s3_checksum            = true
    use_path_style              = true
    use_lockfile                = true
  }

  required_providers {
    sops = {
      source  = "carlpett/sops"
      version = "1.4.1"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "5.30.0"
    }
    http = {
      source = "hashicorp/http"
      version = "3.6.3"
    }
  }
}

data "sops_file" "secrets" {
  source_file = "../secrets.yaml"
}

provider "cloudflare" {
  api_token = data.sops_file.secrets.data["cloudflare.token"]
}

locals {
  domain     = "fouad.dev"
  account_id = data.sops_file.secrets.data["cloudflare.account_id"]
  zone_id    = data.sops_file.secrets.data["cloudflare.zone_id"]
}
