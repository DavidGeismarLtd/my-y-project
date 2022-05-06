const isPageReload = () => document.referrer == window.location.href;
const railsEnv = () => document.body.dataset.env;
const isProductionEnv = () => railsEnv() == 'production';
const isStagingDemoAccount = () => window.location.host.split('.')[0] == 'demo' && railsEnv() == 'staging';

// this handles datalayer front end event
// if this is a page reload we dont want to trigger
document.addEventListener("DOMContentLoaded", () => {
  if ((isProductionEnv() || isStagingDemoAccount()) && !isPageReload()){
    document.querySelectorAll("[datalayer_js_event='click']").forEach(datalayerElement => {
      datalayerElement.addEventListener('click', (event) => {
        let datalayerParams = JSON.parse(datalayerElement.getAttribute('datalayer_params'))
        targetUrl = event.target.href || event.target.closest('a').href;
        let baseParams = {
          eventCallback: function() {
            console.log('in eventCallback')
            if (Turbolinks.supported) {
              return Turbolinks.visit(targetUrl)
            } else {
              widow.location = targetUrl
            }
          },
          eventTimeout: 2000
        }
        console.log('targetUrl', targetUrl)
         window.dataLayer = window.dataLayer || [];
         window.dataLayer.push({ ecommerce: null }); 
         console.log('datalayer front end event :',{
           ...datalayerParams,
           ...baseParams
         })
         window.dataLayer.push({
           ...datalayerParams,
           ...baseParams
         });
      })
    })
  }
})
