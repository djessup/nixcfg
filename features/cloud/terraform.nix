# Terraform / OpenTofu and friends.
{ pkgs, user, ... }:
{
  home-manager.users.${user} = {
    home.packages = with pkgs; [
      pkgsStable.atmos
      pkgsStable.terragrunt # Wrapper for managing multiple modules
      cloudlens # Cloud resource explorer
      opentofu
      packer # Machine image builder
      terraform
      terraform-compliance
      terraform-docs
      terraform-landscape # Plan formatter
      terraformer # Generate terraform from existing infra
      terraforming # Export existing resources to Terraform
      tflint
      tfsec
    ];

    home.shellAliases.tfgo = "terraform plan -out tfplan && terraform apply tfplan";
  };

  homebrew.brews = [ "hashicorp/tap/vault" ];
}
