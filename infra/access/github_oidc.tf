// Demande à AWS de faire confiance à GitHub
resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

// Vérifie la demande de déploiement
data "aws_iam_policy_document" "github_deployer_trust" {
  statement {
    sid     = "GitHubOIDC"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:${var.github_repository}:environment:${var.environment}"]
    }
  }
}

// Rôle IAM pour le déploiement depuis GitHub
resource "aws_iam_role" "github_deployer" {
  name                 = "${local.prefix}-github-deployer"
  assume_role_policy   = data.aws_iam_policy_document.github_deployer_trust.json
  max_session_duration = 3600
}

// Les droits
resource "aws_iam_role_policy_attachment" "github_deployer_state" {
  role       = aws_iam_role.github_deployer.name
  policy_arn = aws_iam_policy.github_deployer_state.arn
}

resource "aws_iam_role_policy_attachment" "github_deployer_network" {
  role       = aws_iam_role.github_deployer.name
  policy_arn = aws_iam_policy.github_deployer_network.arn
}
