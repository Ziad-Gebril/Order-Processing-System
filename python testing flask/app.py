from flask import Flask, render_template, request

app = Flask(__name__)

@app.route("/", methods=["GET", "POST"])
def home():
    greeting = "Welcome from Python!"
    if request.method == "POST":
        username = request.form.get("username", "").strip()
        if username:
            greeting = f"Hello, {username}!"
    return render_template("index.html", greeting=greeting)

if __name__ == "__main__":
    app.run(debug=True)