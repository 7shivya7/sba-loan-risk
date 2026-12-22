// Runs the logistic regression from R/model.R in the browser.
{
  const model = JSON.parse(document.getElementById("model").textContent);
  const field = id => document.getElementById(id);
  const percent = x => Math.round(x * 100) + "%";

  const fill = (id, options, chosen) =>
    options.forEach(o => field(id).add(new Option(o, o, o === chosen, o === chosen)));
  fill("size", model.sizes, "$50K-$100K");
  fill("sector", model.sectors, "Retail");

  // R leaves the first level of each category out of the coefficients, so a missing name counts as 0
  const coef = name => model.coef[name] ?? 0;

  function estimate() {
    const employees = Math.min(Math.max(Number(field("employees").value) || 0, 0), 500);
    const logOdds = coef("(Intercept)")
      + coef("size" + field("size").value)
      + coef("sector" + field("sector").value)
      + coef("business" + field("business").value)
      + coef("guarantee") * Number(field("guarantee").value)
      + coef("log_employees") * Math.log1p(employees)
      + (field("franchise").value === "yes" ? coef("franchiseTRUE") : 0);
    return 1 / (1 + Math.exp(-logOdds));
  }

  function update() {
    const risk = estimate();
    const group = model.groups.filter((g, i) => i === 0 || risk >= g.min_risk).pop();
    field("risk").textContent = percent(risk);
    field("context").textContent =
      `chance of failing, in the model's view. In the 2006 to 2008 test, ${percent(group.actual)} of loans with similar scores failed.`;
  }

  field("estimator").addEventListener("input", update);
  field("estimator").addEventListener("submit", e => e.preventDefault());
  update();
}
