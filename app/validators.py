
def validate_file(request_files):
    if 'file' not in request_files:
        return "No file was found"

    file = request_files['file']

    if file.filename == '':
        return "No file was selected"

    if not file.filename.endswith(f'.csv'):
        return "The file must be a CSV"

    return None
