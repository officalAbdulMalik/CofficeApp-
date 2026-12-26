/** A failure the client should see, sent in the API error envelope (§7). */
export class AppError extends Error {
  constructor(status, code, message, fields = {}) {
    super(message);
    this.status = status;
    this.code = code;
    this.fields = fields;
  }
}

export const invalid = (message, fields = {}) => new AppError(422, 'VALIDATION_FAILED', message, fields);
export const notFound = (message = 'Not found') => new AppError(404, 'NOT_FOUND', message);
export const forbidden = (message = 'You don’t have access to that') => new AppError(403, 'FORBIDDEN', message);
export const unauthenticated = (message = 'Please sign in') => new AppError(401, 'UNAUTHENTICATED', message);
