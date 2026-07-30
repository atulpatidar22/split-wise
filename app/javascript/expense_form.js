function money(cents) {
  return `$${(cents / 100).toFixed(2)}`
}

function parseMoney(value) {
  const amount = parseFloat(value)
  if (Number.isNaN(amount) || amount < 0) return 0
  return Math.round(amount * 100)
}

function parsePercent(value) {
  const amount = parseFloat(value)
  if (Number.isNaN(amount) || amount < 0) return 0
  return amount
}

function splitCents(totalCents, count) {
  if (count <= 0) return []
  const base = Math.floor(totalCents / count)
  const remainder = totalCents % count
  return Array.from({ length: count }, (_, index) => base + (index < remainder ? 1 : 0))
}

function participantIds($table) {
  return $table
    .find("thead th[data-user-id]")
    .map((_, el) => $(el).data("user-id").toString())
    .get()
}

function recalculate() {
  const $table = $("#itemized-expense-table")
  if (!$table.length) return

  const ids = participantIds($table)
  const itemTotals = Object.fromEntries(ids.map((id) => [id, 0]))
  let subtotal = 0
  const involved = new Set()

  $table.find("tbody tr.expense-item-row").each((_, row) => {
    const $row = $(row)
    const amountCents = parseMoney($row.find(".item-amount").val())
    const checked = $row
      .find(".item-participant:checked")
      .map((_, el) => $(el).val().toString())
      .get()
      .sort()

    checked.forEach((id) => involved.add(id))
    subtotal += amountCents

    if (checked.length === 0 || amountCents === 0) return

    const shares = splitCents(amountCents, checked.length)
    checked.forEach((id, index) => {
      itemTotals[id] += shares[index]
    })
  })

  const taxPercent = parsePercent($(".tax-percent-input").val())
  const tipPercent = parsePercent($(".tip-percent-input").val())
  const taxTotal = Math.round((subtotal * taxPercent) / 100)
  const tipTotal = Math.round((subtotal * tipPercent) / 100)
  const billParticipants = Array.from(involved).sort()
  const taxShares = splitCents(taxTotal, billParticipants.length)
  const tipShares = splitCents(tipTotal, billParticipants.length)
  const taxByUser = Object.fromEntries(ids.map((id) => [id, 0]))
  const tipByUser = Object.fromEntries(ids.map((id) => [id, 0]))

  billParticipants.forEach((id, index) => {
    taxByUser[id] = taxShares[index] || 0
    tipByUser[id] = tipShares[index] || 0
  })

  $("#expense-subtotal").text(money(subtotal))
  $("#expense-tax").text(money(taxTotal))
  $("#expense-tip").text(money(tipTotal))
  $("#expense-grand-total").text(money(subtotal + taxTotal + tipTotal))

  ids.forEach((id, index) => {
    const items = itemTotals[id] || 0
    const tax = taxByUser[id] || 0
    const tip = tipByUser[id] || 0
    $table.find("tfoot .person-subtotal").eq(index).text(money(items))
    $table.find("tfoot .person-tax").eq(index).text(money(tax))
    $table.find("tfoot .person-tip").eq(index).text(money(tip))
    $table.find("tfoot .person-grand").eq(index).text(money(items + tax + tip))
  })
}

function nextItemIndex() {
  return $("#expense-items-body tr.expense-item-row").length
}

function buildItemRow(index, participants) {
  const checkboxes = participants
    .map(
      (p) =>
        `<td class="text-center"><input class="form-check-input item-participant" type="checkbox" name="expense[items][${index}][participant_ids][]" value="${p.id}" data-user-id="${p.id}"></td>`
    )
    .join("")

  return `
    <tr class="expense-item-row">
      <td class="col-item"><input class="form-control item-description" name="expense[items][${index}][description]" placeholder="Description" type="text"></td>
      <td class="col-amount"><input class="form-control item-amount" name="expense[items][${index}][amount]" placeholder="0.00" step="0.01" min="0" type="number" inputmode="decimal"></td>
      ${checkboxes}
      <td><button class="btn btn-sm btn-outline-danger remove-item-row" type="button" aria-label="Remove item">&times;</button></td>
    </tr>
  `
}

export function initExpenseForm() {
  const $table = $("#itemized-expense-table")
  if (!$table.length) return

  const participants = $table
    .find("thead th[data-user-id]")
    .map((_, el) => ({ id: $(el).data("user-id"), name: $(el).text().trim() }))
    .get()

  $(document)
    .off(".expenseForm")
    .on("input.expenseForm change.expenseForm", "#expense-form input", recalculate)
    .on("click.expenseForm", "#add-expense-item", (event) => {
      event.preventDefault()
      $("#expense-items-body").append(buildItemRow(nextItemIndex(), participants))
      recalculate()
    })
    .on("click.expenseForm", ".remove-item-row", function (event) {
      event.preventDefault()
      const $rows = $("#expense-items-body tr.expense-item-row")
      if ($rows.length <= 1) {
        $rows.find("input").val("")
        $rows.find(".item-participant").prop("checked", false)
      } else {
        $(this).closest("tr").remove()
      }
      recalculate()
    })

  recalculate()
}
