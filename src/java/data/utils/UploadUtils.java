package data.utils;

import jakarta.servlet.http.Part;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.Set;
import java.util.UUID;

public class UploadUtils {

    private static final Set<String> ALLOWED_EXT = Set.of(".jpg", ".jpeg", ".png", ".webp", ".svg");

    public static String saveProductImage(Part filePart, String skuPrefix) throws IOException {
        if (filePart == null || filePart.getSize() == 0) {
            return null;
        }

        String submittedName = Paths.get(filePart.getSubmittedFileName()).getFileName().toString();
        int dotIdx = submittedName.lastIndexOf('.');
        if (dotIdx < 0) {
            return null;
        }

        String ext = submittedName.substring(dotIdx).toLowerCase();
        if (!ALLOWED_EXT.contains(ext)) {
            return null;
        }

        File uploadFolder = new File(Constants.UPLOAD_DIR);
        if (!uploadFolder.exists()) {
            uploadFolder.mkdirs();
        }

        String safePrefix = (skuPrefix != null && !skuPrefix.isBlank())
                ? skuPrefix.trim().toLowerCase().replaceAll("[^a-z0-9-]", "")
                : "sp";
        String uniqueName = safePrefix + "-" + UUID.randomUUID().toString().substring(0, 8) + ext;

        Path targetPath = Paths.get(Constants.UPLOAD_DIR, uniqueName);
        try (InputStream in = filePart.getInputStream()) {
            Files.copy(in, targetPath, StandardCopyOption.REPLACE_EXISTING);
        }

        return "uploads/" + uniqueName;
    }
}