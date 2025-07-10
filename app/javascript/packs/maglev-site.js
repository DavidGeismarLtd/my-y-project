require("@rails/ujs").start()
require("@rails/activestorage").start()

import { Application } from "@hotwired/stimulus"
import { definitionsFromContext } from "@hotwired/stimulus-webpack-helpers"
window.Stimulus = Application.start()
const context = require.context('../controllers/maglev', true, /_controller\.js$/)

import InlineModal from '../controllers/inline_modal_controller'
window.Stimulus.register('inline-modal', InlineModal)

Stimulus.load(definitionsFromContext(context))
