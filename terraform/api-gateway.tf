resource "aws_apigatewayv2_api" "main" {
  name          = "tech-challenge-api"
  protocol_type = "HTTP"
  description   = "API Gateway for Tech Challenge application"

  cors_configuration {
    allow_origins = ["*"]
    allow_methods = ["GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"]
    allow_headers = ["*"]
    max_age       = 300
  }

  tags = {
    Name        = "tech-challenge-api"
    Environment = var.environment
  }
}

# Integration with Lambda (Authentication)
resource "aws_apigatewayv2_integration" "lambda_auth" {
  api_id           = aws_apigatewayv2_api.main.id
  integration_type = "AWS_PROXY"
  integration_uri  = var.lambda_function_arn

  integration_method      = "POST"
  payload_format_version  = "2.0"
  timeout_milliseconds    = 30000
}

# Route for authentication
resource "aws_apigatewayv2_route" "auth" {
  api_id    = aws_apigatewayv2_api.main.id
  route_key = "POST /auth"
  target    = "integrations/${aws_apigatewayv2_integration.lambda_auth.id}"
}

# Lambda permission for API Gateway
resource "aws_lambda_permission" "api_gateway" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = var.lambda_function_arn
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.main.execution_arn}/*/*"
}

# Integration with EKS (Application endpoints)
# Note: This requires the Kubernetes service to be deployed first
# You may need to use a data source or import the service after deployment

resource "aws_apigatewayv2_integration" "eks_alb" {
  api_id           = aws_apigatewayv2_api.main.id
  integration_type = "HTTP_PROXY"
  integration_uri  = "http://${data.kubernetes_service.app.status.0.load_balancer.0.ingress.0.hostname}"

  integration_method = "ANY"
  timeout_milliseconds = 30000
}

# Default route (all other paths go to EKS)
resource "aws_apigatewayv2_route" "default" {
  api_id    = aws_apigatewayv2_api.main.id
  route_key = "$default"
  target    = "integrations/${aws_apigatewayv2_integration.eks_alb.id}"
}

# Stage for production
resource "aws_apigatewayv2_stage" "prod" {
  api_id      = aws_apigatewayv2_api.main.id
  name        = "prod"
  auto_deploy = true

  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.api_gateway.arn
    format = jsonencode({
      requestId      = "$context.requestId"
      ip             = "$context.identity.sourceIp"
      requestTime    = "$context.requestTime"
      httpMethod     = "$context.httpMethod"
      routeKey       = "$context.routeKey"
      status         = "$context.status"
      protocol       = "$context.protocol"
      responseLength = "$context.responseLength"
    })
  }

  tags = {
    Name        = "tech-challenge-api-prod"
    Environment = var.environment
  }
}

# CloudWatch Log Group for API Gateway
resource "aws_cloudwatch_log_group" "api_gateway" {
  name              = "/aws/apigateway/${aws_apigatewayv2_api.main.name}"
  retention_in_days = 7

  tags = {
    Name = "tech-challenge-api-logs"
  }
}

# Data source for Kubernetes service
data "kubernetes_service" "app" {
  metadata {
    name      = "tech-challenge-app"
    namespace = "tech-challenge"
  }

  depends_on = [module.eks]
}
