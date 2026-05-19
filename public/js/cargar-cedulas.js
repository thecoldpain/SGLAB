document.addEventListener("DOMContentLoaded", function () {
  fetch("api/cedulas.php")
    .then(res => res.json())
    .then(data => {
      const select = document.getElementById("cedula");
      select.innerHTML = '<option value="">-- Seleccione --</option>';

      data.forEach(ci => {
        const option = document.createElement("option");
        option.value = ci;
        option.textContent = ci;  // solo la cédula
        select.appendChild(option);
      });
    })
    .catch(error => {
      console.error("Error al cargar cédulas:", error);
      document.getElementById("cedula").innerHTML =
        '<option value="">(Error al cargar)</option>';
    });
});
