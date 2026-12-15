#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QProcess>
#include <QDir>

// Only the explicit Apply action crosses from the preview into Plasma.
class Plasma : public QObject {
    Q_OBJECT
    QProcess request;
public:
    explicit Plasma(const QString &python) {
        request.setProgram(python);
        connect(&request, &QProcess::finished, this, [this](int code, QProcess::ExitStatus status) {
            const auto message = QString::fromUtf8(request.readAllStandardError()).trimmed();
            emit completed(code == 0 && status == QProcess::NormalExit, message);
        });
        connect(&request, &QProcess::errorOccurred, this, [this](QProcess::ProcessError err) {
            if (err == QProcess::FailedToStart) emit completed(false, request.errorString());
        });
    }
    Q_INVOKABLE void apply(const QString &id, int speed, bool paused) {
        if (request.state() != QProcess::NotRunning) return;
        request.setArguments({"desktop.py", id, QString::number(speed), paused ? "1" : "0"});
        request.start();
    }
signals:
    void completed(bool success, QString message);
};

int main(int argc, char **argv) {
    QGuiApplication app(argc, argv);
    app.setApplicationName("Native Wall");
    if (argc < 2) return 2;
    Plasma plasma(app.arguments().at(1));
    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("plasmaBridge", &plasma);
    engine.load(QUrl::fromLocalFile(QDir::current().absoluteFilePath("Preview.qml")));
    if (engine.rootObjects().isEmpty()) return 1;
    return app.exec();
}

#include "launcher.moc"
