//= require active_admin/base

// An app may check the selection before ActiveAdmin opens a batch dialog: this
// refuses "Merge Selected" for fewer than two rows with an error flash. The
// capture-phase listener runs before ActiveAdmin's handler.
document.addEventListener("click", function (event) {
  var item = event.target.closest('a.batch_action[data-action="merge"]');
  if (!item || document.querySelectorAll("input.collection_selection:checked").length >= 2) return;

  event.preventDefault();
  event.stopImmediatePropagation();
  var flash = document.createElement("div");
  flash.className = "flash flash_error";
  flash.textContent = "Select at least two customers to merge";
  document.querySelector(".flashes").appendChild(flash);
}, true);
