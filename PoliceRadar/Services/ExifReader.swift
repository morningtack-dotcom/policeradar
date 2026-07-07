import Foundation
import ImageIO
import CoreLocation

struct ExifPhotoMetadata {
    let coordinate: CLLocationCoordinate2D?
    let timestamp: Date?
}

/// Читает геометку и время съёмки из EXIF фото при создании метки (см. ТЗ §2).
/// Если данных нет — вызывающий код должен подставить текущую геопозицию/время устройства.
enum ExifReader {
    static func metadata(from imageData: Data) -> ExifPhotoMetadata {
        guard let source = CGImageSourceCreateWithData(imageData as CFData, nil),
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any] else {
            return ExifPhotoMetadata(coordinate: nil, timestamp: nil)
        }

        var coordinate: CLLocationCoordinate2D?
        if let gps = properties[kCGImagePropertyGPSDictionary] as? [CFString: Any],
           let lat = gps[kCGImagePropertyGPSLatitude] as? Double,
           let latRef = gps[kCGImagePropertyGPSLatitudeRef] as? String,
           let lon = gps[kCGImagePropertyGPSLongitude] as? Double,
           let lonRef = gps[kCGImagePropertyGPSLongitudeRef] as? String {
            let signedLat = latRef == "S" ? -lat : lat
            let signedLon = lonRef == "W" ? -lon : lon
            coordinate = CLLocationCoordinate2D(latitude: signedLat, longitude: signedLon)
        }

        var timestamp: Date?
        if let exif = properties[kCGImagePropertyExifDictionary] as? [CFString: Any],
           let dateString = exif[kCGImagePropertyExifDateTimeOriginal] as? String {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy:MM:dd HH:mm:ss"
            timestamp = formatter.date(from: dateString)
        }

        return ExifPhotoMetadata(coordinate: coordinate, timestamp: timestamp)
    }
}
