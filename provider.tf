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
  authorization = "user:e39e69fa69fe831c19b7bb64e43ea9900aca784d642fe505d48055ef"
}
