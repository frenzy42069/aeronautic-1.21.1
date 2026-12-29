// Aero Armory: disable only the Create Nuclear Tech gun integrations.
ServerEvents.recipes(event => {
  const weapons = { id: /^gz:(chemica\/)?gun\/.+$/ }
  event.remove(weapons)
})
