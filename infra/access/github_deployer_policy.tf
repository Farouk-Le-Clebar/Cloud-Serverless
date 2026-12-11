locals {
  prefix = "clouding-${var.environment}"
}

data "aws_iam_policy_document" "github_deployer_state" {
  statement {
    sid       = "StateBucketList"
    effect    = "Allow"
    actions   = ["s3:ListBucket"]
    resources = ["arn:aws:s3:::${local.state_bucket}"]
  }

  statement {
    sid       = "FoundationStateObjects"
    actions   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = ["arn:aws:s3:::${local.state_bucket}/foundation/*"]
  }
}

resource "aws_iam_policy" "github_deployer_state" {
  name        = "${local.prefix}-github-deployer-state"
  description = "Accès au state Terraform de la pile foundation pour le deployer GitHub"
  policy      = data.aws_iam_policy_document.github_deployer_state.json
}

data "aws_iam_policy_document" "github_deployer_network" {
  statement {
    sid = "FoundationNetwork"
    actions = [
      // lecture (refresh Terraform)
      "ec2:Describe*",

      // VPC
      "ec2:CreateVpc",
      "ec2:DeleteVpc",
      "ec2:ModifyVpcAttribute",

      // sous-réseaux
      "ec2:CreateSubnet",
      "ec2:DeleteSubnet",
      "ec2:ModifySubnetAttribute",

      // passerelle Internet
      "ec2:CreateInternetGateway",
      "ec2:DeleteInternetGateway",
      "ec2:AttachInternetGateway",
      "ec2:DetachInternetGateway",

      // tables de routage et routes
      "ec2:CreateRouteTable",
      "ec2:DeleteRouteTable",
      "ec2:CreateRoute",
      "ec2:DeleteRoute",
      "ec2:ReplaceRoute",
      "ec2:AssociateRouteTable",
      "ec2:DisassociateRouteTable",

      // NAT (prd) : IP élastique + passerelle NAT
      "ec2:AllocateAddress",
      "ec2:ReleaseAddress",
      "ec2:DisassociateAddress",
      "ec2:CreateNatGateway",
      "ec2:DeleteNatGateway",

      // tags (default_tags du provider)
      "ec2:CreateTags",
      "ec2:DeleteTags",
    ]
    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "aws:RequestedRegion"
      values   = [var.region]
    }
  }
}

resource "aws_iam_policy" "github_deployer_network" {
  name        = "${local.prefix}-github-deployer-network"
  description = "Réseau de la pile foundation (VPC, sous-réseaux, routes, NAT) pour le deployer GitHub"
  policy      = data.aws_iam_policy_document.github_deployer_network.json
}
