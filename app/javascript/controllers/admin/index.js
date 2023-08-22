import { Application } from "@hotwired/stimulus"
import { definitionsFromContext } from "@hotwired/stimulus-webpack-helpers"
// import NestedForm from 'stimulus-rails-nested-form'
import NestedForm from 'stimulus-rails-nested-form/dist/stimulus-rails-nested-form.umd.js'

window.Stimulus = Application.start()

window.Stimulus.register('nested-form', NestedForm)
const context = require.context('.', true, /_controller\.js$/)
Stimulus.load(definitionsFromContext(context))
