// app/javascript/controllers/duration_slider_controller.js
import { Controller } from '@hotwired/stimulus';
import noUiSlider from "nouislider";

export default class extends Controller {
  connect() {
    debugger;
    const sliderElement = this.element.querySelector("#duration-slider");
    const min = parseInt(sliderElement.dataset.durationSliderMinValue);
    const max = parseInt(sliderElement.dataset.durationSliderMaxValue);
    const startMin = parseInt(sliderElement.dataset.durationSliderStartMin);
    const startMax = parseInt(sliderElement.dataset.durationSliderStartMax);

    noUiSlider.create(sliderElement, {
      start: [startMin, startMax],
      connect: true,
      range: {
        min: min,
        max: max,
      },
      tooltips: true,
      format: {
        to: (value) => Math.round(value),
        from: (value) => Number(value)
      }
    });

    // Update hidden inputs whenever the slider changes
    sliderElement.noUiSlider.on("update", (values) => {
      document.getElementById("duration_min").value = values[0];
      document.getElementById("duration_max").value = values[1];
    });
  }
}
