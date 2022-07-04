import { Application } from "@hotwired/stimulus"
import { definitionsFromContext } from "@hotwired/stimulus-webpack-helpers"
import Reveal from 'stimulus-reveal-controller'
window.Stimulus = Application.start()
window.Stimulus.register('reveal', Reveal)
const context = require.context('.', true, /_controller\.js$/)
Stimulus.load(definitionsFromContext(context))
