/* CarePoint - small client-side helpers (non-security relevant) */
document.addEventListener('DOMContentLoaded', function () {
  document.querySelectorAll('.alert').forEach(function (el) {
    setTimeout(function () { el.style.display = 'none'; }, 6000);
  });
});
