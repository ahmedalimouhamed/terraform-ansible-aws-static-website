output "server_ip" {
  description = "IP publique du serveur web"
  value = aws_instance.web_server.public_ip
}

output "server_url" {
  description = "URL du site web"
  value = "https://${aws_instance.web_server.public_ip}"
}

output "ssh_command" {
  description = "Commande SSH pour se connecter"
  value = "ssh -i web-key.pem ubuntu@${aws_instance.web_server.public_ip}"
}