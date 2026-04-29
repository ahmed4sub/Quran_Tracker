import os
import sys

from PyQt5.QtGui import QGuiApplication
from PyQt5.QtQml import QQmlApplicationEngine
from PyQt5.QtCore import QUrl
from backend.backend import Backend

def main():
    # Create the Qt application (QML uses QGuiApplication)
    app = QGuiApplication(sys.argv)

    # Create the QML engine
    engine = QQmlApplicationEngine()

    backend = Backend()
    engine.rootContext().setContextProperty("backend", backend)

    # Build path to Main.qml (adjust if your path is different)
    current_dir = os.path.dirname(os.path.abspath(__file__))
    qml_file = os.path.join(current_dir, "ui", "Main.qml")

    # Load the QML file
    engine.load(QUrl.fromLocalFile(qml_file))

    # If loading failed, exit with error
    if not engine.rootObjects():
        sys.exit(-1)

    # Start Qt event loop
    sys.exit(app.exec_())

if __name__ == "__main__":
    main()
    
