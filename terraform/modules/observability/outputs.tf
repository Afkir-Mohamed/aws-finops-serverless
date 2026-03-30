output "grafana_public_ip" {
  value = aws_eip.grafana.public_ip
}

output "grafana_url" {
  value = "http://${aws_eip.grafana.public_ip}:3000"
}

output "ssh_command" {
  value = "ssh -i ~/.ssh/finops-grafana ubuntu@${aws_eip.grafana.public_ip}"
}
