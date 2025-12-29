terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

# ==================================================
# Réseau Docker
# ==================================================
resource "docker_network" "ia_network" {
  name   = "ia-network"
  driver = "bridge"
}

# ==================================================
# Volumes persistants
# ==================================================
resource "docker_volume" "ollama_storage" {
  name = "ollama_storage"
}

resource "docker_volume" "webui_storage" {
  name = "webui_storage"
}

# ==================================================
# Conteneur Ollama
# ==================================================
resource "docker_container" "ollama" {
  name  = "ollama"
  image = "ollama/ollama:latest"

  restart = "always"

  ports {
    internal = 11434
    external = 11434
  }

  mounts {
    target = "/root/.ollama"
    source = docker_volume.ollama_storage.name
    type   = "volume"
  }

  networks_advanced {
    name = docker_network.ia_network.name
  }
}

# ==================================================
# Conteneur Open WebUI
# ==================================================
resource "docker_container" "webui" {
  name  = "open-webui"
  image = "ghcr.io/open-webui/open-webui:main"

  restart = "always"

  depends_on = [
    docker_container.ollama
  ]

  ports {
    internal = 8080
    external = 3000
  }

  env = [
    "OLLAMA_BASE_URL=http://ollama:11434"
  ]

  mounts {
    target = "/app/backend/data"
    source = docker_volume.webui_storage.name
    type   = "volume"
  }

  networks_advanced {
    name = docker_network.ia_network.name
  }
}
