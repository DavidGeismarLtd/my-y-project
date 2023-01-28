const defaultTheme = require('tailwindcss/defaultTheme')

module.exports = {
  plugins: [
    require('@tailwindcss/forms'),
    require('@tailwindcss/aspect-ratio')
  ],
  variants: {
    extend: {
      // ...
     flexGrow: ['hover', 'focus'],
    }
  },
  theme: {
    screens: {
      'xs': '384px',
      ...defaultTheme.screens,
    },
    container: {
      center: true,
      screens: {
        sm: '640px',
        md: '768px',
        lg: '1024px',
        xl: '1280px',
        '2xl': '1280px',
      },
    },
    extend: {
      transitionProperty: {
        'height': 'height'
      },
      colors: {
        facebookBlue: '#0473E6',
        googleRed: '#E94334',
        transparent: 'transparent',
        current: 'currentColor',
        error: '#FF0034',
        gray: {
          100: '#FAFAFA'
        },
        brand: {
          500: '#4437C8',
          200: '#041136'
        },
        accent: '#FFD029',
        gradient: {
          end: '#021B79',
          start: '#0575E6',
        }
      },
      minHeight: {
        50: '50rem',
      },
      maxHeight: {
        '1/2': '50%',
        '1/4': '25%',
        '3/4': '75%',
      },
      fontSize: {
        '10xl': '10rem',
      },
      opacity: {
        15: '0.15',
      },
      borderRadius: {
        default: '0.25rem',
      },
      spacing: {
        18: '4.5rem',
        500: '500px',
        80: '20rem',
        100: '25rem',
      },
      maxWidth: {
        xxxs: '10rem',
        xxs: '15rem',
        '3/4': '75%',
        '280': '280px',
      },
    },
    fontFamily: {
      sans: [
        "Raleway",
        "sans-serif"
      ],
    }
  }
}
