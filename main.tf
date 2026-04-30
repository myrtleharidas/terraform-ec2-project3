resource "aws_key_pair" "auth_key" {
  key_name   = "${var.project_name}-${var.project_environment}"
  public_key = file("mykey.pub")

  tags = {
    Name = "${var.project_name}-${var.project_environment}"
  }
}

resource "aws_security_group" "webserver" {

  name        = "${var.project_name}-${var.project_environment}-webserver"
  description = "${var.project_name}-${var.project_environment}-webserver"

  tags = {
    Name = "${var.project_name}-${var.project_environment}-webserver"

  }
}

resource "aws_security_group_rule" "webserver_http" {

  type              = "ingress"
  from_port         = 80
  to_port           = 80
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.webserver.id
}

resource "aws_security_group_rule" "webserver_https" {

  type              = "ingress"
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.webserver.id
}


resource "aws_security_group_rule" "webserver_egress" {

  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.webserver.id
}

resource "aws_security_group" "remote" {

  name        = "${var.project_name}-${var.project_environment}-remote"
  description = "${var.project_name}-${var.project_environment}-remote"

  tags = {
    Name = "${var.project_name}-${var.project_environment}-remote"

  }
}


resource "aws_security_group_rule" "remote_ssh" {

  type              = "ingress"
  from_port         = 22
  to_port           = 22
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.remote.id
}

resource "aws_security_group_rule" "remote_egress" {

  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.remote.id
}


resource "aws_eip" "webserver" {
  instance = aws_instance.webserver.id
  domain   = "vpc"
}

resource "aws_instance" "webserver" {

  ami                    = var.instance_ami
  instance_type          = var.instance_type
  key_name               = aws_key_pair.auth_key.key_name
  vpc_security_group_ids = [aws_security_group.webserver.id, aws_security_group.remote.id]
  user_data              = file("setup.sh")
  tags = {
    "Name" = "${var.project_name}-${var.project_environment}-webserver"
  }
}



data "aws_route53_zone" "domain" {
  name         = var.domain_name
  private_zone = false
}

resource "aws_route53_record" "webserver" {
  zone_id = data.aws_route53_zone.domain.zone_id
  name    = var.hostname
  type    = "A"
  ttl     = 300
  records = [ aws_eip.webserver.public_ip ]
}
