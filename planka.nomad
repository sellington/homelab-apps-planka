job "planka" {
  datacenters = ["homelab"]
  type        = "service"

  group "app" {
    count = 1

    network {
      mode = "bridge"
      port "http" {
        to = 1337
      }
      port "db" {
        to = 5432
      }
    }

    task "db" {
      driver = "docker"
      
      lifecycle {
        hook = "prestart"
        sidecar = true
      }

      config {
        image = "postgres:17"
        ports = ["db"]
        volumes = [
          "/mnt/storage/planka/db:/var/lib/postgresql/data"
        ]
      }

      env {
        POSTGRES_DB       = "planka"
        POSTGRES_USER     = "planka"
        POSTGRES_PASSWORD = "PlankaPass123!"
      }

      service {
        name = "planka-db"
        port = "db"
        check {
          type     = "tcp"
          interval = "60s"
          timeout  = "15s"
        }
      }

      resources {
        cpu    = 200
        memory = 512
      }
    }

    task "server" {
      driver = "docker"

      config {
        image = "ghcr.io/plankanban/planka@sha256:ce9a46e1359f61fb3aa0fae618ec111d5b5e534fdb285bf6056fa17a94bcd004"
        ports = ["http"]
        volumes = [
          "/mnt/storage/planka/data:/app/public/user-avatars",
          "/mnt/storage/planka/data:/app/public/attachments",
          "/mnt/storage/planka/data:/app/private/attachments"
        ]
      }

      env {
        DATABASE_URL            = "postgresql://planka:PlankaPass123!@127.0.0.1:5432/planka"
        SECRET_KEY_BASE         = "ff080193b7aad0d214622d8cd5b4e8128d223b24c6ff7c1bb8d643b52e60110dcc82dec3bd68ff73896a39565d2fb8e6973b498cf4d45dfc9936220c20190bc5"
        BASE_URL                = "https://planka.sellingtron.com"
        TRUST_PROXY             = "1"
        DEFAULT_ADMIN_EMAIL     = "demo@demo.demo"
        DEFAULT_ADMIN_PASSWORD  = "demo"
        DEFAULT_ADMIN_NAME      = "Demo User"
        DEFAULT_ADMIN_USERNAME  = "demo"
      }

      service {
        name = "planka"
        port = "http"
        tags = [
          "traefik.enable=true",
          "traefik.http.routers.planka.rule=Host(`planka.lab.sellingtron.com`)",
          "traefik.http.routers.planka.entrypoints=websecure",
          "traefik.http.routers.planka.tls.certresolver=letsencrypt",
          "traefik.http.routers.planka-external.rule=Host(`planka.sellingtron.com`)",
          "traefik.http.routers.planka-external.entrypoints=websecure",
          "traefik.http.routers.planka-external.tls.certresolver=letsencrypt"
        ]
        
        check {
          type         = "http"
          path         = "/"
          interval     = "30s"
          timeout      = "10s"
        }
      }

      resources {
        cpu    = 500
        memory = 1024
      }
    }
  }
}
