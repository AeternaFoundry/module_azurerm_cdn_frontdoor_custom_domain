variable "cdn_frontdoor_custom_domains" {
  description = <<EOT
Map of cdn_frontdoor_custom_domains, attributes below
Required:
    - cdn_frontdoor_profile_id
    - host_name
    - name
    - tls (block):
        - cdn_frontdoor_secret_id (optional)
        - certificate_type (optional)
        - cipher_suite (optional, block):
            - custom_ciphers (optional, block):
                - tls12 (optional)
                - tls13 (optional)
            - type (required)
        - minimum_version (optional)
Optional:
    - dns_zone_id
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    cdn_frontdoor_profile_id = string
    host_name                = string
    name                     = string
    dns_zone_id              = optional(string)
    tls = object({
      cdn_frontdoor_secret_id = optional(string)
      certificate_type        = optional(string)
      cipher_suite = optional(object({
        custom_ciphers = optional(object({
          tls12 = optional(set(string))
          tls13 = optional(set(string))
        }))
        type = string
      }))
      minimum_version = optional(string)
    })
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.cdn_frontdoor_custom_domains : (
        can(regex("^(/[^/]+/[^/]+)+$", v.cdn_frontdoor_profile_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.cdn_frontdoor_custom_domains : (
        v.dns_zone_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.dns_zone_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.cdn_frontdoor_custom_domains : (
        (length(v.host_name) >= 1 && length(v.host_name) <= 253)
      )
    ])
    error_message = "all of: must be between 1 and 253 characters (1 further check(s) enforced by the provider, not mirrored here)"
  }
  validation {
    condition = alltrue([
      for k, v in var.cdn_frontdoor_custom_domains : (
        v.tls.certificate_type == null || (contains(["CustomerCertificate", "ManagedCertificate"], v.tls.certificate_type))
      )
    ])
    error_message = "must be one of: \"CustomerCertificate\", \"ManagedCertificate\""
  }
  validation {
    condition = alltrue([
      for k, v in var.cdn_frontdoor_custom_domains : (
        v.tls.minimum_version == null || (contains(["TLS12"], v.tls.minimum_version))
      )
    ])
    error_message = "must be one of: \"TLS12\""
  }
  validation {
    condition = alltrue([
      for k, v in var.cdn_frontdoor_custom_domains : (
        v.tls.cdn_frontdoor_secret_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.tls.cdn_frontdoor_secret_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.cdn_frontdoor_custom_domains : (
        v.tls.cipher_suite == null || (contains(["Customized", "TLS12_2023", "TLS12_2022"], v.tls.cipher_suite.type))
      )
    ])
    error_message = "must be one of: \"Customized\", \"TLS12_2023\", \"TLS12_2022\""
  }
  validation {
    condition = alltrue([
      for k, v in var.cdn_frontdoor_custom_domains : (
        v.tls.cipher_suite == null || (v.tls.cipher_suite.custom_ciphers == null || (v.tls.cipher_suite.custom_ciphers.tls13 == null || (alltrue([for x in v.tls.cipher_suite.custom_ciphers.tls13 : contains(["TLS_AES_128_GCM_SHA256", "TLS_AES_256_GCM_SHA384"], x)]))))
      )
    ])
    error_message = "must be one of: \"TLS_AES_128_GCM_SHA256\", \"TLS_AES_256_GCM_SHA384\""
  }
  # Note: 2 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

