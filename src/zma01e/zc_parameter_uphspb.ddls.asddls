@EndUserText.label: 'Parameters file upload Tỷ lệ phân bổ'
@Metadata.allowExtensions: true
define abstract entity ZC_PARAMETER_UPHSPB
{
 // Ẩn nếu cần
  @Semantics.largeObject: {
    mimeType: 'MimeType',
    fileName: 'Filename',
    contentDispositionPreference: #ATTACHMENT
  }
  attachment            : zattachment;
   @Semantics.mimeType: true
  mimetype              : zde_desc_255;
  filename              : zde_desc_255;
}
