from PIL import Image

def pad_image(input_path, output_path, padding_factor=1.5):
    try:
        img = Image.open(input_path).convert("RGBA")
        width, height = img.size
        
        new_width = int(width * padding_factor)
        new_height = int(height * padding_factor)
        
        # Create a new transparent image
        new_img = Image.new("RGBA", (new_width, new_height), (0, 0, 0, 0))
        
        # Calculate position to center the original image
        x_offset = (new_width - width) // 2
        y_offset = (new_height - height) // 2
        
        new_img.paste(img, (x_offset, y_offset), img)
        
        new_img.save(output_path)
        print(f"Successfully created padded image at {output_path}")
        
    except Exception as e:
        print(f"Error processing image: {e}")

if __name__ == "__main__":
    pad_image("assets/images/logo.png", "assets/images/logo_padded.png", padding_factor=1.5)
