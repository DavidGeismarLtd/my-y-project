require("@rails/ujs").start()
require("@rails/activestorage").start()

import css from '../styles/maglev-site.css';

import { Application } from "@hotwired/stimulus"
import { definitionsFromContext } from "@hotwired/stimulus-webpack-helpers"
window.Stimulus = Application.start()
const context = require.context('../maglev/controllers', true, /_controller\.js$/)

import InlineModal from '../controllers/inline_modal_controller'
window.Stimulus.register('inline-modal', InlineModal)

Stimulus.load(definitionsFromContext(context))
