import defaultTheme from 'tailwindcss/defaultTheme'

// at the moment it is possible to have only one tailwind.config.js file in the project because the tailwindcss-rails gem does not support multiple files
// however tailwind supports that https://tailwindcss.com/blog/tailwindcss-v3-2#multiple-config-files-in-one-project-using-config
export default {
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
    function({ addComponents }) {
      addComponents({
        '.riseup-container': {
          '--bs-gutter-x': '1.5rem',
          '--bs-gutter-y': '0',
          paddingRight: 'calc(var(--bs-gutter-x) * 0.5)',
          paddingLeft: 'calc(var(--bs-gutter-x) * 0.5)',
          marginRight: 'auto',
          marginLeft: 'auto',
          maxWidth: '100%',
        }
      });
    },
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
    },
    function({ addUtilities }) {
      const rtlUtilities = {
        // Text alignment - swap left/right in RTL
        'html[dir="rtl"] .text-left': {
          'text-align': 'right',
        },
        'html[dir="rtl"] .text-right': {
          'text-align': 'left',
        },

        // Float - swap left/right in RTL
        'html[dir="rtl"] .float-left': {
          float: 'right',
        },
        'html[dir="rtl"] .float-right': {
          float: 'left',
        },

        // Common margins - swap left/right in RTL
        'html[dir="rtl"] .ml-1': { 'margin-left': '0', 'margin-right': '0.25rem' },
        'html[dir="rtl"] .mr-1': { 'margin-right': '0', 'margin-left': '0.25rem' },
        'html[dir="rtl"] .ml-2': { 'margin-left': '0', 'margin-right': '0.5rem' },
        'html[dir="rtl"] .mr-2': { 'margin-right': '0', 'margin-left': '0.5rem' },
        'html[dir="rtl"] .ml-3': { 'margin-left': '0', 'margin-right': '0.75rem' },
        'html[dir="rtl"] .mr-3': { 'margin-right': '0', 'margin-left': '0.75rem' },
        'html[dir="rtl"] .ml-4': { 'margin-left': '0', 'margin-right': '1rem' },
        'html[dir="rtl"] .mr-4': { 'margin-right': '0', 'margin-left': '1rem' },
        'html[dir="rtl"] .ml-6': { 'margin-left': '0', 'margin-right': '1.5rem' },
        'html[dir="rtl"] .mr-6': { 'margin-right': '0', 'margin-left': '1.5rem' },

        // Common padding - swap left/right in RTL
        'html[dir="rtl"] .pl-1': { 'padding-left': '0', 'padding-right': '0.25rem' },
        'html[dir="rtl"] .pr-1': { 'padding-right': '0', 'padding-left': '0.25rem' },
        'html[dir="rtl"] .pl-2': { 'padding-left': '0', 'padding-right': '0.5rem' },
        'html[dir="rtl"] .pr-2': { 'padding-right': '0', 'padding-left': '0.5rem' },
        'html[dir="rtl"] .pl-3': { 'padding-left': '0', 'padding-right': '0.75rem' },
        'html[dir="rtl"] .pr-3': { 'padding-right': '0', 'padding-left': '0.75rem' },
        'html[dir="rtl"] .pl-4': { 'padding-left': '0', 'padding-right': '1rem' },
        'html[dir="rtl"] .pr-4': { 'padding-right': '0', 'padding-left': '1rem' },
        'html[dir="rtl"] .pl-6': { 'padding-left': '0', 'padding-right': '1.5rem' },
        'html[dir="rtl"] .pr-6': { 'padding-right': '0', 'padding-left': '1.5rem' },

        // Positioning - swap left/right in RTL
        'html[dir="rtl"] .left-0': { left: 'auto', right: '0' },
        'html[dir="rtl"] .right-0': { right: 'auto', left: '0' },
        'html[dir="rtl"] .left-4': { left: 'auto', right: '1rem' },
        'html[dir="rtl"] .right-4': { right: 'auto', left: '1rem' },
      }
      addUtilities(rtlUtilities)
    }
  ],
  variants: {
    extend: {
     textColor: ['hover'],
     flexGrow: ['hover', 'focus']
    }
  },
  theme: {
    transitionDuration: {
      DEFAULT: '250ms'
    },
    TransitionEvent: {
      DEFAULT: 'ease'
    },
    container: {
      center: true
    },
    extend: {
      transitionProperty: {
        'height': 'height'
      },
      colors: {
        stripe: "#635BFF",
        "yunoo-primary-orange": "#FFA168",
        "yunoo-primar-burnt-orange": "#EA6852",
        "yunoo-primary-aubergine": "#363a71",
        facebookBlue: '#0473E6',
        googleRed: '#E94334',
        transparent: 'transparent',
        current: 'currentColor',
        error: '#FF0034',
        riseup:  {
          'emphasis-color': '#F26A5B',
          'emphasis-color-light': '#FFF7F6',
          'inputs-background-blue': '#F2F7FC',
          'inputs-border-default': '#E7EDF7',
          'inputs-border-darker': '#B2BBCB',
          'subtle-background': '#F8FCFD',
          'dark-blue-background': '#32325D',
          'light-background': '#FDFEFF',
          'light-hero-background': '#F7F9FC',
          'text-light-gray': '#8898AA',
          'text-dark-gray': '#8B8E94',
          'text-light-blue': '#1796C1',
          'text-success': '#007831',
          'border-success': '#00C851',
          'bg-success': '#F7FDFA',
          'text-empty': '#8B8E94',
          'border-empty': '#8B8E94',
          'bg-empty': '#F3F3F3',
          'bg-dark': "#020621",
          primary: {
            50: '#ffedeb',
            100: '#fce1de',
            200: '#fac3bd',
            300: '#f7a69d',
            400: '#f5887c',
            500: '#F26A5B',
            600: '#da5f52',
            700: '#c25549',
            800: '#a94a40',
            900: '#914037',
          },
          secondary: {
            50: '#ebebef',
            100: '#d6d6df',
            200: '#c2c2ce',
            300: '#adadbe',
            400: '#9999ae',
            500: '#84849e',
            600: '#70708e',
            700: '#5b5b7d',
            800: '#47476d',
            900: '#32325d',
          },
          gray: {
            lightest: '#f8f8f8',
            light: '#f2f7fc',
            medium: '#e7edf7',
            dark: '#c9d2e0',
          },
          info: {
            50: '#f8fcfd',
            100: '#d1eaf3',
            200: '#a2d5e6',
            300: '#74c0da',
            400: '#45abcd',
            500: '#1796c1',
            600: '#1587ae',
            700: '#12789a',
            800: '#106987',
            900: '#0e5a74',
          },
          success: {
            50: '#f7fdfa',
            100: '#ccf4dc',
            200: '#99e9b9',
            300: '#66de97',
            400: '#33d374',
            500: '#00c851',
            600: '#00b449',
            700: '#00a041',
            800: '#008c39',
            900: '#007831',
          },
          warning: {
            50: '#fffdf7',
            100: '#fdf1cc',
            200: '#fbe399',
            300: '#f8d566',
            400: '#f6c733',
            500: '#f4b900',
            600: '#dca700',
            700: '#c39400',
            800: '#ab8200',
            900: '#926f00',
          },
          danger: {
            50: '#fef9f9',
            100: '#f8d7da',
            200: '#f1aeb5',
            300: '#ea868f',
            400: '#e35d6a',
            500: '#dc3545',
            600: '#c6303e',
            700: '#b02a37',
            800: '#9a2530',
            900: '#842029',
          },
          light_message: {
            info_text: '#0E5A74',
            warning_text: '#926F00',
            success_text: '#007831',
            danger_text: '#842029',
            info_border: '#1796C1',
            warning_border: '#F4B900',
            success_border: '#00C851',
            danger_border: '#DC3545',
            info_background: '#F8FCFD',
            warning_background: '#FFFDF7',
            success_background: '#F7FDFA',
            danger_background: '#FEF9F9',
            info_progressbar: '#A2D5E6',
            warning_progressbar: '#FBE399',
            success_progressbar: '#99E9B9',
            danger_progressbar: '#F1AEB5',
            info_close_button: '#d1eaf3',
            warning_close_button: '#fdf1cc',
            success_close_button: '#ccf4dc',
            danger_close_button: '#f8d7da',
          },
          light_button: {
            disabled_text: '#8B8E94',
            disabled_background: '#F3F3F3',
            disabled_border: '#CCCCCC',
          },
          light_form: {
            placeholder: '#B2BBCB',
            label: '#B2BBCB',
            input_background: '#F2F7FC',
            input_background_focus: '#FFFFFF',
            input_background_error: '#FEF9F9',
            input_border: '#E7EDF7',
            input_border_focus_hover: '#B2BBCB',
            input_border_error: '#dc3545',
            disabled_input_background: '#F3F3F3',
            disabled_input_border: '#CCCCCC',
            input_background_blue_variant: '#FFFFFF',
            error_text: '#842029',
            input_border_error_hover: '#dc3545',
            input_border_error_focus: '#dc3545',
          },
          light_panel: {
            background: '#ffffff',
          },
          contrast: {  // Adding contrast colors
            primary: '#582822',
            secondary: '#32325D',
            grayLight: '#8898AA',
            grayDark: '#151515',
            info: '#0E5A74',
            success: '#013D19',
            warning: '#926F00',
            danger: '#582822',
          },
          light: {
            gray: '#b2bbcb',
            primary: '#F8F9FC',
          },
          dark: {
            blue: '#32325d',
          },
          light_text: '#32325d',
          light_border_focus: '#0078FF',
          light_shadow_focus: '#B1D5FF',
          light_disabled_border_focus: '#797979',
          light_disabled_shadow_focus: '#CCCCCC',
          gray: '#607D8B',
          primary: '#104C81',
          accent: '#0E416D',
        },
        gray: {
          100: '#FAFAFA',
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
        riseup: {
          'md': '0.875rem',  // 14px
          'sm': '0.825rem',  // 13px
          'xsm': '0.75rem',  // 12px
        },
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
        riseup: {  // Adding Riseup spacing values
          0: '0',
          1: '0.25rem',  // 4px
          2: '0.5rem',   // 8px
          3: '0.75rem',  // 12px
          4: '1rem',     // 16px (default)
          5: '1.25rem',  // 20px
          6: '1.5rem',   // 24px
          7: '2rem',     // 32px
          8: '2.5rem',   // 40px
          9: '3rem',     // 48px
          10: '3.5rem',  // 56px
          11: '4rem',    // 64px
        },
      },
      maxWidth: {
        xxxs: '10rem',
        xxs: '15rem',
        '3/4': '75%',
        '280': '280px',
        'riseup-container': '1400px'
      },
    },
    fontFamily: {
      sans: [
        "Open Sans",
        "sans-serif"
      ],
    }
  },
}
