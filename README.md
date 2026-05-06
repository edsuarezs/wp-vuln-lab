# WordPress Vulnerable Lab — Terraform + Ansible

Lab educativo de ciberseguridad con WordPress. Diseñado para ejercicios
controlados de pentesting en entornos académicos.

## Estructura

```
wp-vuln-lab/
├── terraform/
│   ├── main.tf                          # Crea Droplet + Firewall + genera inventario Ansible
│   └── terraform.tfvars.example         # Variables de ejemplo
├── ansible/
│   ├── ansible.cfg                      # Config de Ansible
│   ├── playbook.yml                     # Playbook principal
│   ├── group_vars/
│   │   └── all.yml                      # Variables editables (usuarios, passwords, plugins)
│   └── roles/
│       └── wordpress-vuln/
│           ├── tasks/main.yml           # 11 fases de instalación
│           ├── handlers/main.yml        # Handlers de Apache
│           └── templates/
│               ├── wordpress.conf.j2    # VirtualHost Apache
│               ├── wp-config.php.j2     # Config de WordPress
│               ├── htaccess.j2          # Rewrite rules
│               └── landing.html.j2      # Landing Desplegando en Viernes
├── .gitignore
└── README.md
```

## Requisitos

- Terraform >= 1.3.0
- Ansible >= 2.12
- Cuenta en DigitalOcean con API token
- SSH key configurada

## Uso rápido (3 comandos)

```bash
# 1. Crear el Droplet
cd terraform/
cp terraform.tfvars.example terraform.tfvars
# Editar terraform.tfvars con tu token
terraform init && terraform apply

# 2. Esperar ~30 segundos a que el Droplet inicie

# 3. Configurar todo con Ansible
cd ../ansible/
ansible-playbook -i inventory.ini playbook.yml
```

Tiempo total: ~5 minutos.

## Qué se instala

| Componente | Versión | Notas |
|---|---|---|
| Ubuntu | 22.04 LTS | Imagen base |
| Apache | 2.4.52 | Con mod_rewrite |
| PHP | 8.1 | Nativo de Ubuntu 22.04 |
| MySQL | 8.x | Con BD y usuario creados |
| WordPress | Latest | Última versión |
| Simple File List | 4.2.2 | CVE-2020-12832 — File Upload |
| WP GDPR Compliance | 1.4.2 | Escalada de privilegios |

## Vulnerabilidades disponibles

| Vuln | Plugin/Feature | Herramienta | Dificultad |
|---|---|---|---|
| Enumeración usuarios | wp-json API | WPScan / curl | ⭐ |
| Brute force wp-login | xmlrpc.php | WPScan | ⭐ |
| File Upload / RCE | Simple File List | curl / Burp | ⭐⭐ |
| Escalada privilegios | WP GDPR | curl / Burp | ⭐⭐ |

## URLs del lab

Después de desplegar:

| Qué | URL |
|---|---|
| Landing | `http://IP/` |
| WordPress | `http://IP/wordpress` |
| WP Admin | `http://IP/wordpress/wp-admin` |
| Flag web | `http://IP/wordpress/flag.txt` |

## Credenciales

| Usuario | Password | Rol |
|---|---|---|
| admin | admin123 | Administrador |
| student | 12345 | Subscriber |

## Personalización

Edita `ansible/group_vars/all.yml` para cambiar:
- Credenciales de WordPress y MySQL
- Plugins vulnerables (agregar/quitar)
- Flags del CTF
- Habilitar/deshabilitar landing page

## Comandos útiles

```bash
# Verificar estado del lab
ansible -i inventory.ini lab -m shell -a "curl -s -o /dev/null -w '%{http_code}' http://localhost/wordpress/"

# Re-ejecutar solo la parte de plugins
ansible-playbook -i inventory.ini playbook.yml --tags plugins

# Destruir todo
cd ../terraform && terraform destroy
```

## Costo estimado

| Recurso | Costo |
|---|---|
| Droplet s-1vcpu-1gb | $0.009/hora ≈ $0.04 por lab de 4h |
| Lab de un día completo | ~$0.22 USD |

## ADVERTENCIA

Este lab es intencionalmente vulnerable. Destruirlo con
`terraform destroy` al terminar. No dejar expuesto.
