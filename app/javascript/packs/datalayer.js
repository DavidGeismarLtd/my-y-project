const isPageReload = () => document.referrer == window.location.href;
const railsEnv = () => document.body.dataset.env;
const isProductionEnv = () => railsEnv() == 'production';
const isStagingDemoAccount = () => window.location.host.split('.')[0] == 'demo' && railsEnv() == 'staging';

// this handles datalayer front end event
// if this is a page reload we dont want to trigger
document.addEventListener("turbolinks:load", () => {
  var railsEnv = document.body.dataset.env
  if ((isProductionEnv() || isStagingDemoAccount()) && !isPageReload()){
    document.querySelectorAll("[datalayer_js_event='click']").forEach(datalayerElement => {
      datalayerElement.addEventListener('click', (event) => {
        let datalayerParams = JSON.parse(datalayerElement.getAttribute('datalayer_params'))
        let baseParams = {
          eventCallback: function() {
            window.location = targetUrl
          },
          eventTimeout: 2000
        }
        targetUrl = event.target.href || event.target.closest('a').href;
        console.log('targetUrl', targetUrl)
         window.dataLayer = window.dataLayer || [];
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
