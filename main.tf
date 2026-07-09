resource "aws_instance" "DockerDemo" {
    ami = data.aws_ami.joindevops.id
    instance_type = "t3.micro"
    vpc_security_group_ids = [aws_security_group.allow_docker.id]
    #userdata
    user_data = templatefile("${path_module}/docker.sh.tftpl", {
        partition_number = 4
        extend_size = 30
    })

    root_block_device {
        volume_size           = 10    # Size of the volume in GiB
        volume_type           = "gp3"   # General Purpose SSD (gp3 is recommended)
        tags = {
            Name = "docker"
            Project = "roboshop"
            Environment = "dev"
}
}

   tags = {
    Name = "DockerDemo"
    Project = "roboshop"
    Environment = "Dev"
   }
}

# It creates in default VPC
resource "aws_security_group" "dockersg" {
  name        = "dockersg"
  description = "Allow TLS inbound traffic and all outbound traffic"

  ingress {
    from_port        = 22
    to_port          = 22
    protocol         = "tcp"
    cidr_blocks      =  ["${chomp(data.http.my_public_ip.response_body)}/32"]
  }

  ingress {
    from_port        = 80
    to_port          = 80
    protocol         = "tcp"
    cidr_blocks      =  ["0.0.0.0/0"]
  }

  ingress {
    from_port        = 8080
    to_port          = 8080
    protocol         = "tcp"
    cidr_blocks      =  ["0.0.0.0/0"]
  }

  ingress {
    from_port        = 8081
    to_port          = 8081
    protocol         = "tcp"
    cidr_blocks      =  ["0.0.0.0/0"]
  }
  
  # outbound traffic
  egress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1" # all traffic
    cidr_blocks      = ["0.0.0.0/0"]
  }

  tags = {
    Name = "dockersg"
    Project = "roboshop"
    Environment = "dev"
  }
}