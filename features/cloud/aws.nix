# AWS: CLIs, Adobe KLAM credential helper and scheduled access-key rotation.
{
  inputs,
  pkgs,
  user,
  ...
}:
{
  home-manager.users.${user} = {
    home.packages = with pkgs; [
      inputs.klam-shucker.packages.${stdenv.hostPlatform.system}.default # credential_process wrapper for KLAM
      aws-cdk-cli
      aws-gate # SSH and port forwarding
      aws-iam-authenticator # Authenticate to EKS with IAM
      aws-rotate-key # Access key rotator
      aws-sam-cli # Serverless Application Model CLI
      aws-vault # Credentials manager
      awscli2
      awslogs # CloudWatch logs viewer
      cw # CloudWatch logs tool
      eksctl # EKS cluster management
    ];

    # Declarative key-rotation jobs (module: modules/home/aws-key-rotation.nix, docs/aws-key-rotation.md)
    services.awsKeyRotation = {
      enable = true;
      logRetentionDays = 90;

      jobs.ausgovstg = {
        enable = true;
        profile = "ausgovstg";
        rotation = {
          every.months = 3;
          anchorDate = "2026-01-12";
        };
        trigger = {
          time = "03:00";
          runAtLoad = true;
        };
      };

      jobs.ausgovprd = {
        enable = true;
        profile = "ausgovprd";
        rotation = {
          every.days = 60;
          anchorDate = "2026-01-20";
        };
        trigger = {
          time = "04:00";
          runAtLoad = true;
        };
      };
    };
  };
}
