terraform {
  required_providers {
    unleash = {
      source  = "Unleash/unleash"
      version = "2.0.2"
    }
  }
}

provider "unleash" {
  base_url      = "http://localhost:4242"
  authorization = "user:79b30e96dfe28156e0455d434ff4b3ee0c6af0799921d3644ccaf55e"
}
