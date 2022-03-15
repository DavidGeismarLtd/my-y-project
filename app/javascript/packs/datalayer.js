document.addEventListener("turbolinks:load", () => {
  var railsEnv = document.body.dataset.env
  if (railsEnv == 'production' || (railsEnv == 'staging' &&  window.location.host.split('.')[0] == 'demo')){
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
