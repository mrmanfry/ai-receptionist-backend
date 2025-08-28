variable "project_id" {
  description = "ID del progetto Google Cloud"
  type        = string
}

variable "region" {
  description = "Regione per il deploy"
  type        = string
  default     = "europe-west1"
}

variable "function_name" {
  description = "Nome della Cloud Function"
  type        = string
  default     = "ai-receptionist-prototype-echo"
}

variable "runtime" {
  description = "Runtime Python per la funzione"
  type        = string
  default     = "python311"
}

variable "entry_point" {
  description = "Punto di ingresso della funzione"
  type        = string
  default     = "handle_call"
}

variable "memory" {
  description = "Memoria allocata per la funzione"
  type        = string
  default     = "256Mi"
}

variable "timeout" {
  description = "Timeout della funzione in secondi"
  type        = number
  default     = 60
}

variable "max_instances" {
  description = "Numero massimo di istanze"
  type        = number
  default     = 100
}

variable "source_dir" {
  description = "Directory del codice sorgente"
  type        = string
  default     = "../"
}
