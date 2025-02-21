import { Application } from "@hotwired/stimulus"
import { definitionsFromContext } from "@hotwired/stimulus-webpack-helpers"
// import NestedForm from 'stimulus-rails-nested-form'
import NestedForm from 'stimulus-rails-nested-form/dist/stimulus-rails-nested-form.umd.js'
import FloatingMenuController from "../floating_menu_controller"
import AccordionController from "../accordion_controller"

window.Stimulus = Application.start()

window.Stimulus.register('nested-form', NestedForm)
window.Stimulus.register('floating-menu', FloatingMenuController)
window.Stimulus.register('accordion', AccordionController)
const context = require.context('.', true, /_controller\.js$/)
Stimulus.load(definitionsFromContext(context))