class Photo::ProcessingJob < ApplicationJob
  include ActiveJob::Continuable

  def perform(photo)
    step :generate_thumbnail do
      photo.file.analyze unless photo.file.analyzed?
      
      photo.thumbnail.attach(
        io: generate_vips_thumbnail(photo),
        filename: "thumb_#{photo.file.filename}",
        content_type: photo.file.content_type
      )
    end

    step :extract_exif do
      taken_at = exif_taken_at(photo)
      photo.update_column(:taken_at, taken_at) if taken_at
    end
  end

  private

  def generate_vips_thumbnail(photo)
    photo.file.open do |tmp|
      image = ImageProcessing::Vips
        .source(tmp)
        .resize_to_limit(800, 800)
        .convert("jpeg")
        .call

      File.open(image.path)
    end
  end

  def exif_taken_at(photo)
    return unless photo.file.analyzed?

    metadata = photo.file.metadata
    raw = metadata["DateTime"] || metadata["DateTimeOriginal"]
    return unless raw

    DateTime.strptime(raw, "%Y:%m:%d %H:%M:%S").in_time_zone rescue nil
  end
end
