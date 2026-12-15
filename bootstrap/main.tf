
resource "aws_sns_topic" "budget_alert" {
  # checkov:skip=CKV_AWS_26: aws managed sns key
  name = "aws-budget-alerts-topic"
}


data "aws_iam_policy_document" "sns_topic_policy" {
  statement {
    sid    = "AllowAWSBudgetsToPublish"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["budgets.amazonaws.com"]
    }

    actions   = ["SNS:Publish"]
    resources = [aws_sns_topic.budget_alert.arn]
  }
}

resource "aws_sns_topic_policy" "budget_alerts_policy" {
  arn    = aws_sns_topic.budget_alert.arn
  policy = data.aws_iam_policy_document.sns_topic_policy.json
}

resource "aws_sns_topic_subscription" "email_target" {
  topic_arn = aws_sns_topic.budget_alert.arn
  protocol  = "email"
  endpoint  = var.email
}

resource "aws_budgets_budget" "monthly_cost" {
  name         = var.budget_name
  budget_type  = "COST"
  limit_amount = var.amount
  limit_unit   = var.unit
  time_unit    = var.time_unit

  notification {
    comparison_operator = "GREATER_THAN"
    threshold           = var.threshold
    threshold_type      = "PERCENTAGE"
    notification_type   = "ACTUAL"

    # SNS Topic Notification
    subscriber_sns_topic_arns = [aws_sns_topic.budget_alert.arn]
  }

  # Ensure the policy is attached before creating the budget
  depends_on = [aws_sns_topic_policy.budget_alerts_policy]
}
