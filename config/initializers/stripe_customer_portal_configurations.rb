STRIPE_CUSTOMER_PORTAL_CONFIGURATIONS = {
  organization: {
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
      },
      subscription_pause: {
        enabled: false
      },
      subscription_update: {
        enabled: true,
        default_allowed_updates: [
          "price",
          "quantity",
          "promotion_code",
        ]
      }
    }
  },
  individual: {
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
      },
      subscription_pause: {
        enabled: false
      },
      subscription_update: {
        enabled: true,
        default_allowed_updates: [
          "price",
          "promotion_code",
        ]
      }
    }
  }
}
