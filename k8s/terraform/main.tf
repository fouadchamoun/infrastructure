terraform {
  backend "s3" {
    bucket                      = "fchamoun-opentofu-states"
    key                         = "k8s/terraform.tfstate"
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
    kubernetes = {
      source = "hashicorp/kubernetes"
      version = "3.6.0"
    }
    argocd = {
      source = "argoproj-labs/argocd"
      version = "7.18.0"
    }
  }
}

provider "sops" {}

provider "kubernetes" {
  config_path = "~/.kube/configs/fouadflix-talos"
}

provider "argocd" {
  use_local_config = true
  context = "argocd.homelab.fouad.dev"
}

ephemeral "sops_file" "secrets" {
  source_file = "secrets.sops.yaml"
}
