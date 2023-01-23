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
    container: {
      center: true,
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
    screens: {
      xxs: '280px',
      xs: '320px',
      sm: '375px',
      md: '768px',
      lg: '1024px',
      xl: '1280px',
    },
    fontFamily: {
      sans: [
        "Raleway",
        "sans-serif"
      ],
    }
  }
}
