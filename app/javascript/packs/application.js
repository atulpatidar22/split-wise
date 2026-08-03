import Rails from "@rails/ujs"
import Turbolinks from "turbolinks"
import * as ActiveStorage from "@rails/activestorage"
import "channels"

import jQuery from 'jquery';
window.$ = jQuery
window.jQuery = jQuery

import "bootstrap/dist/css/bootstrap.min.css"
import "jgrowl/jquery.jgrowl.min.css"
import "bootstrap/dist/js/bootstrap"
require("jgrowl")
import { initExpenseForm } from "../expense_form"

Rails.start()
Turbolinks.start()
ActiveStorage.start()

document.addEventListener("turbolinks:load", () => {
  initExpenseForm()
})
