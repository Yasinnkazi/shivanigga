"""
CarePoint - Hospital SQL Injection Laboratory (Shiva Khan)

Educational SQL Injection lab built around a fictional hospital management
system. Every database query in this project is built with raw SQL string
concatenation - no prepared statements, no escaping, no parameterisation.
This is INTENTIONAL so students can see how SQL Injection works in a
healthcare context and why it must be prevented.

WARNING: intentionally vulnerable application. Classroom / controlled lab
use ONLY. Must never be deployed on a public server.

Author: Shiva Khan | TY B.Sc. Computer Science
"""

import os
import sqlite3
from datetime import datetime

from flask import (
    Flask,
    redirect,
    render_template,
    request,
    session,
    url_for,
)

from database import get_db, init_db

app = Flask(__name__, static_folder="assets", static_url_path="/assets")
app.secret_key = "shiva-khan-carepoint-lab-2026"

# Create + seed the SQLite database on startup (idempotent). On Vercel the
# file lives in /tmp and is re-seeded on every cold start - fine for a lab.
init_db()

NAV_ITEMS = [
    {"label": "Home", "endpoint": "index", "icon": "\U0001F3E5"},
    {"label": "Patients", "endpoint": "patients", "icon": "\U0001F468"},
    {"label": "Pharmacy", "endpoint": "pharmacy", "icon": "\U0001F48A"},
    {"label": "Lab Reports", "endpoint": "lab", "icon": "\U0001F52C"},
    {"label": "Doctor Login", "endpoint": "doctor_login", "icon": "\U0001F9D1"},
    {"label": "Admin", "endpoint": "admin_login", "icon": "\U0001F511"},
]


@app.context_processor
def inject_nav():
    return {"nav_items": NAV_ITEMS, "now": datetime.now()}


def run(sql, args=()):
    """Run a query inside a connection and return rows (or None on error)."""
    conn = get_db()
    try:
        cur = conn.execute(sql, args)
        rows = cur.fetchall()
        conn.close()
        return rows
    except sqlite3.Error:
        conn.close()
        return None


# ============================================================
# HOME
# ============================================================
@app.route("/")
def index():
    departments = run(
        "SELECT department, COUNT(*) AS patients FROM patients "
        "GROUP BY department ORDER BY patients DESC"
    ) or []
    totals = {
        "patients": (run("SELECT COUNT(*) AS c FROM patients") or [{"c": 0}])[0]["c"],
        "doctors": (run("SELECT COUNT(*) AS c FROM doctors") or [{"c": 0}])[0]["c"],
        "medicines": (run("SELECT COUNT(*) AS c FROM medicines") or [{"c": 0}])[0]["c"],
    }
    return render_template(
        "index.html",
        active="index",
        departments=departments,
        totals=totals,
    )


# ============================================================
# PATIENT RECORD LOOKUP (INTENTIONALLY VULNERABLE)
# ============================================================
@app.route("/patients", methods=["GET", "POST"])
def patients():
    patient = None
    executed_sql = None
    searched = False

    if request.method == "POST":
        pid = request.form.get("patient_id", "").strip()
        searched = True
        # INTENTIONALLY VULNERABLE: raw concatenation in a WHERE clause.
        sql = "SELECT * FROM patients WHERE patient_id = '" + pid + "'"
        executed_sql = sql
        rows = run(sql)
        if rows:
            patient = rows[0]

    return render_template(
        "patients.html",
        active="patients",
        patient=patient,
        executed_sql=executed_sql,
        searched=searched,
    )


# ============================================================
# PHARMACY SEARCH (INTENTIONALLY VULNERABLE)
# ============================================================
@app.route("/pharmacy", methods=["GET", "POST"])
def pharmacy():
    query = ""
    executed_sql = None
    medicines = []

    if request.method == "POST":
        query = request.form.get("q", "").strip()
        # INTENTIONALLY VULNERABLE: raw concatenation inside a LIKE clause.
        sql = "SELECT * FROM medicines WHERE name LIKE '%" + query + "%'"
        executed_sql = sql
        medicines = run(sql) or []
    else:
        medicines = run("SELECT * FROM medicines ORDER BY name") or []

    return render_template(
        "pharmacy.html",
        active="pharmacy",
        medicines=medicines,
        query=query,
        executed_sql=executed_sql,
    )


# ============================================================
# LAB REPORT LOOKUP (INTENTIONALLY VULNERABLE)
# ============================================================
@app.route("/lab", methods=["GET", "POST"])
def lab():
    report = None
    executed_sql = None
    searched = False

    if request.method == "POST":
        code = request.form.get("report_code", "").strip()
        searched = True
        # INTENTIONALLY VULNERABLE: raw concatenation in a WHERE clause.
        sql = "SELECT * FROM lab_reports WHERE report_code = '" + code + "'"
        executed_sql = sql
        rows = run(sql)
        if rows:
            report = rows[0]

    return render_template(
        "lab.html",
        active="lab",
        report=report,
        executed_sql=executed_sql,
        searched=searched,
    )


# ============================================================
# DOCTOR LOGIN (INTENTIONALLY VULNERABLE)
# ============================================================
@app.route("/login", methods=["GET", "POST"])
def doctor_login():
    error = None
    executed_sql = None

    if request.method == "POST":
        username = request.form.get("username", "")
        password = request.form.get("password", "")
        # INTENTIONALLY VULNERABLE: raw SQL concatenation.
        sql = (
            "SELECT * FROM doctors WHERE username = '"
            + username
            + "' AND password = '"
            + password
            + "'"
        )
        executed_sql = sql
        rows = run(sql)
        if rows:
            doctor = rows[0]
            session["doc_id"] = doctor["id"]
            session["doc_name"] = doctor["full_name"]
            session["doc_spec"] = doctor["specialization"]
            return redirect(url_for("dashboard"))
        error = "Invalid doctor credentials."

    return render_template(
        "doctor_login.html",
        active="doctor_login",
        error=error,
        executed_sql=executed_sql,
    )


# ============================================================
# DOCTOR DASHBOARD (safe after login)
# ============================================================
@app.route("/dashboard")
def dashboard():
    if "doc_id" not in session:
        return redirect(url_for("doctor_login"))

    doc_id = session["doc_id"]
    my_patients = run(
        "SELECT * FROM patients WHERE doctor_id = ? ORDER BY admitted_on DESC",
        (doc_id,),
    ) or []
    my_appointments = run(
        "SELECT * FROM appointments WHERE doctor_id = ? ORDER BY id DESC",
        (doc_id,),
    ) or []
    return render_template(
        "dashboard.html",
        active="dashboard",
        my_patients=my_patients,
        my_appointments=my_appointments,
    )


# ============================================================
# ADMIN LOGIN (INTENTIONALLY VULNERABLE)
# ============================================================
@app.route("/admin", methods=["GET", "POST"])
def admin_login():
    error = None
    executed_sql = None

    if request.method == "POST":
        username = request.form.get("username", "")
        password = request.form.get("password", "")
        # INTENTIONALLY VULNERABLE: raw SQL concatenation.
        sql = (
            "SELECT * FROM admins WHERE username = '"
            + username
            + "' AND password = '"
            + password
            + "'"
        )
        executed_sql = sql
        rows = run(sql)
        if rows:
            admin = rows[0]
            session["admin_id"] = admin["id"]
            session["admin_name"] = admin["full_name"]
            return redirect(url_for("admin_panel"))
        error = "Invalid admin credentials."

    return render_template(
        "admin_login.html",
        active="admin_login",
        error=error,
        executed_sql=executed_sql,
    )


# ============================================================
# ADMIN PANEL (after login)
# ============================================================
@app.route("/admin/panel")
def admin_panel():
    if "admin_id" not in session:
        return redirect(url_for("admin_login"))

    doctors = run("SELECT * FROM doctors ORDER BY id") or []
    patients = run("SELECT * FROM patients ORDER BY id") or []
    appointments = run(
        "SELECT a.*, p.full_name AS patient_name, d.full_name AS doctor_name "
        "FROM appointments a JOIN patients p ON a.patient_id = p.patient_id "
        "JOIN doctors d ON a.doctor_id = d.id ORDER BY a.id DESC"
    ) or []
    return render_template(
        "admin_panel.html",
        active="admin_panel",
        doctors=doctors,
        patients=patients,
        appointments=appointments,
    )


# ============================================================
# LOGOUT
# ============================================================
@app.route("/logout")
def logout():
    session.clear()
    return redirect(url_for("index"))


if __name__ == "__main__":
    port = int(os.environ.get("PORT", 5000))
    app.run(host="0.0.0.0", port=port, debug=True)
