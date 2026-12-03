provider "aws" {
  region = "us-east-1"
}

resource "aws_instance" "amazonlinux1" {
  ami           = "ami-000d209a4fc9822c4"
  instance_type = "t3.micro"
  key_name      = "N.Virginia"

  tags = {
    Name = "workernode1"
  }
}

resource "aws_instance" "amazonlinux2" {
  ami           = "ami-000d209a4fc9822c4"
  instance_type = "t3.micro"
  key_name      = "N.Virginia"

  tags = {
    Name = "workernode2"
  }
}

resource "aws_instance" "ubuntu1" {
  ami           = "ami-02fffd5f990bcc920"
  instance_type = "c7i-flex.large"
  key_name      = "N.Virginia"

  tags = {
    Name = "workernode3"
  }
}

resource "aws_instance" "ubuntu2" {
  ami           = "ami-02fffd5f990bcc920"
  instance_type = "c7i-flex.large"
  key_name      = "N.Virginia"

  tags = {
    Name = "workernode4"
  }
}

