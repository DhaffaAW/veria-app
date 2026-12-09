using System;
using System.IO;
using System.Threading.Tasks;
using Windows.Graphics.Imaging;
using Windows.Media.Ocr;
using Windows.Storage;

class Program {
    static async Task Main(string[] args) {
        string path = args.Length > 0 ? args[0] : @"C:\Users\asus\AppData\Local\Temp\orca-paste-1793181197549-7a23e2f1-9e8a-45ad-991f-eb05955f0831.png";
        var file = await StorageFile.GetFileFromPathAsync(Path.GetFullPath(path));
        using var stream = await file.OpenAsync(FileAccessMode.Read);
        var decoder = await BitmapDecoder.CreateAsync(stream);
        var bitmap = await decoder.GetSoftwareBitmapAsync();
        var engine = OcrEngine.TryCreateFromUserProfileLanguages() 
                     ?? OcrEngine.TryCreateFromLanguage(new Windows.Globalization.Language("en-US"));
        var result = await engine.RecognizeAsync(bitmap);
        Console.WriteLine("=== OCR RESULT ===");
        foreach (var line in result.Lines) {
            Console.WriteLine(line.Text);
        }
        Console.WriteLine("==================");
    }
}
