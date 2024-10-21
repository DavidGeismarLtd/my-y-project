const defaultTheme = require('tailwindcss/defaultTheme')

module.exports = {
  content: [
    './public/*.html',
    './app/components/**/*.{erb,rb}',
    './app/helpers/**/*.rb',
    './app/javascript/**/*.js',
    './app/views/**/*.{erb,haml,html,slim}',
    './node_modules/tailwindcss-stimulus-components/dist/*.js',
    './app/assets/stylesheets/**/*.css',
    './app/assets/stylesheets/administrate/**/*.css',  // Add this line for custom administrate styles
  ],
  plugins: [
    require('@tailwindcss/forms'),
    require('@tailwindcss/aspect-ratio'),
    require('@tailwindcss/typography'),
    require('@tailwindcss/container-queries'),
    function({ addUtilities }) {
      const newUtilities = {
        '.no-spinner::-webkit-inner-spin-button': {
          '-webkit-appearance': 'none',
          'margin': '0',
        },
        '.no-spinner::-webkit-outer-spin-button': {
          '-webkit-appearance': 'none',
          'margin': '0',
        },
        '.no-spinner': {
          '-moz-appearance': 'textfield',
        }
      }

      addUtilities(newUtilities, ['responsive'])
    }
  ],
  variants: {
    extend: {
     textColor: ['hover'],
     flexGrow: ['hover', 'focus']
    }
  },
  theme: {
    container: {
      center: true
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
        riseup:  {
          gray: '#607D8B',
          primary: '#104C81',
          accent: '#0E416D',
        },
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
  },
}