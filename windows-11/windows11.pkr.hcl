packer {
  required_plugins {
    vmware = {
      version = ">= 1.0.0"
      source  = "github.com/hashicorp/vmware"
    }
    vagrant = {
      version = ">= 1.1.0"
      source  = "github.com/hashicorp/vagrant"
    }
  }
}

# ---------------------------------------------------------------------------
# CONFIGURATION DE L'ISO SOURCE
# ---------------------------------------------------------------------------
variable "iso_path" {
  type    = string
  default = "/home/rafael/deployment/OSimages/Microsoft/Windows/Windows Client/Win11_25H2_French_x64_v2.iso"
}

# Déclaration de la variable du mot de passe
variable "winrm_password" {
  type        = string
  description = "Le mot de passe WinRM de l'administrateur"
  sensitive   = true 
}

source "vmware-iso" "win11_deploy" {
  # Chemin vers ton ISO
  iso_url              = var.iso_path
  iso_checksum         = "none" 
  
  vm_name              = "Win11-Deployed-Lab"
  guest_os_type        = "windows11-64"
  version              = "19" # Version matérielle requise pour le vTPM natif
  
  # Configuration Réseau
  network_adapter_type = "vmxnet3"
  network              = "nat"
  headless             = false

  # FIX AFFICHAGE & VNC : Évite les conflits de sockets locaux sous Linux
  vnc_bind_address     = "127.0.0.1"
  vnc_disable_password = true

  # Ressources de la VM
  cpus                 = 4
  memory               = 8192
  disk_size            = 80000 
  disk_type_id         = "0"
  
  # Configuration avancée vTPM / Secure Boot pour Windows 11
  # (L'encryption requiert des paramètres précis pour ne pas bloquer le démarrage)
  vmx_data = {
    "firmware"                      = "efi"
    "uefi.secureBootEnabled"        = "TRUE"
    "managedVM.allowRootless"       = "TRUE"
    "encryption.keySafe"            = "TRUE"
    "vtpm.present"                  = "TRUE"
    "encryption.data"               = "00000000000000000000000000000000"
    "virtualHW.version"             = "19"
  }

  # Connexion Packer <-> VM
  communicator         = "winrm"
  winrm_username       = "Administrator"
  winrm_password       = var.winrm_password
  winrm_timeout        = "4h"

  # Injection du fichier de réponse pour l'autoinstall
  floppy_content = {
    "autounattend.xml" = templatefile("./answer_files/autounattend.xml", {
      winrm_password = var.winrm_password
    })
  }

  # Commande d'extinction propre
  shutdown_command     = "shutdown /s /t 10 /f /t 0"
}

build {
  sources = ["source.vmware-iso.win11_deploy"]

  # Exécution du script de post-configuration
  provisioner "powershell" {
    script = "./scripts/final-setup.ps1"
  }

  # Exportation finale en Box Vagrant
  post-processor "vagrant" {
    keep_input_artifact = false
    output              = "win11-25h2-vmware.box"
    provider_override   = "vmware"
  }
}