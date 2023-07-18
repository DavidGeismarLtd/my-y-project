#  the organization configuration will be the default configuration on the stripe dashboard
# this must be configured during the setup process
# ORGANIZATION_STRIPE_CUSTOMER_PORTAL_CONFIGURATION = {
#   business_profile: {
#     headline: "Manage your organization billing",
#   },
#   features: {
#     customer_update: {
#       enabled: true,
#       allowed_updates: [
#         "name",
#         "phone",
#         "email",
#         "tax_id",
#         "address",
#       ],
#     },
#     invoice_history: {
#       enabled: true
#     },
#     payment_method_update: {
#       enabled: true
#     },
#     subscription_cancel: {
#       enabled: true,
#       cancellation_reason: {
#         enabled: true,
#         options: [
#           "too_expensive",
#           "missing_features",
#           "switched_service",
#           "unused",
#           "customer_service",
#           "too_complex",
#           "low_quality",
#           "other"
#         ]
#       },
#       mode: "at_period_end"
#     },
#     subscription_pause: {
#       enabled: false
#     },
#     subscription_update: {
#       enabled: true,
#       default_allowed_updates: [
#         "quantity"
#       ]
#     }
#   }
# }

INDIVIDUAL_STRIPE_CUSTOMER_PORTAL_CONFIGURATION = {
  business_profile: {
    headline: "Manage your billing",
  },
  features: {
    customer_update: {
      enabled: true,
      allowed_updates: [
        "name",
        "phone",
        "email",
        "tax_id",
        "address",
      ],
    },
    invoice_history: {
      enabled: true
    },
    payment_method_update: {
      enabled: true
    },
    subscription_cancel: {
      enabled: true,
      cancellation_reason: {
        enabled: true,
        options: [
          "too_expensive",
          "missing_features",
          "switched_service",
          "unused",
          "customer_service",
          "too_complex",
          "low_quality",
          "other"
        ]
      },
      mode: "at_period_end"
    }
  }
}
