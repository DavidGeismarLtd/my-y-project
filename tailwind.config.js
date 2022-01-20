module.exports = {
  theme: {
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
        xs: '0.625rem',
        xsm: '0.780rem',
        mdsm: '1.15rem',
        md: '1.3rem',
        lg: '1.5rem',
        xl: '2rem',
        '2xl': '2.5rem',
        '3xl': '3rem',
        '4xl': '3.5rem',
        '5xl': '5rem',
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
        xxs: '15rem',
        '3/4': '75%',
        '280': '280px',
      },
    },
    screens: {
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
