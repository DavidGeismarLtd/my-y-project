import { Application } from "@hotwired/stimulus"
import { definitionsFromContext } from "@hotwired/stimulus-webpack-helpers"
import Reveal from 'stimulus-reveal-controller'
import CheckboxSelectAll from 'stimulus-checkbox-select-all'
import { Tabs } from "tailwindcss-stimulus-components"
window.Stimulus = Application.start()
window.Stimulus.register('tabs', Tabs)
window.Stimulus.register('reveal', Reveal)
window.Stimulus.register('checkbox-select-all', CheckboxSelectAll)
const context = require.context('.', true, /_controller\.js$/)
Stimulus.load(definitionsFromContext(context))
