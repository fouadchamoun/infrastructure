terraform {
  backend "s3" {
    bucket                      = "fchamoun-opentofu-states"
    key                         = "talos/terraform.tfstate"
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
      source = "carlpett/sops"
      version = "1.4.1"
    }
    talos = {
      source  = "siderolabs/talos"
      version = "0.12.0"
    }
    scaleway = {
      source = "scaleway/scaleway"
      version = "2.94.1"
    }
  }
}

provider "sops" {}

provider "scaleway" {
  profile = "personal-secrets-manager"
}
