#!/bin/bash
# Crea un usuario de despliegue con acceso SSH y directorio ~/apps/
# Uso: sudo bash create-deploy-user.sh <nombre_usuario>

set -e

USERNAME="$1"

if [ -z "$USERNAME" ]; then
  echo "Uso: $0 <nombre_usuario>"
  exit 1
fi

# Crear usuario sin shell interactiva de login completa
useradd -m -s /bin/bash "$USERNAME"

# Crear directorio de apps con permisos correctos
mkdir -p "/home/$USERNAME/apps"
chown "$USERNAME:$USERNAME" "/home/$USERNAME/apps"
chmod 750 "/home/$USERNAME/apps"

# Crear directorio .ssh
mkdir -p "/home/$USERNAME/.ssh"
chmod 700 "/home/$USERNAME/.ssh"
touch "/home/$USERNAME/.ssh/authorized_keys"
chmod 600 "/home/$USERNAME/.ssh/authorized_keys"
chown -R "$USERNAME:$USERNAME" "/home/$USERNAME/.ssh"

# Añadir usuario al grupo docker para que pueda ejecutar docker compose
usermod -aG docker "$USERNAME"

echo "Usuario '$USERNAME' creado correctamente."
echo "  -> Home:  /home/$USERNAME"
echo "  -> Apps:  /home/$USERNAME/apps/"
echo "  -> Grupo: docker"
echo ""
echo "Pasos siguientes:"
echo "  1. Añadir clave pública SSH a /home/$USERNAME/.ssh/authorized_keys"
echo "  2. O establecer contraseña con: sudo passwd $USERNAME"
