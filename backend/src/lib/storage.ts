import { AwsClient } from 'aws4fetch';
import type { Env } from '../config/env';

/** Penyimpanan berkas privat dengan protokol S3, misalnya untuk video pengguna. */
export class Storage {
  private readonly client: AwsClient;
  private readonly base: string;

  constructor(env: Env) {
    const { STORAGE_ENDPOINT, STORAGE_BUCKET, STORAGE_ACCESS_KEY, STORAGE_SECRET_KEY } = env;
    if (!STORAGE_ENDPOINT || !STORAGE_BUCKET || !STORAGE_ACCESS_KEY || !STORAGE_SECRET_KEY) {
      throw new Error('Isi semua variabel STORAGE_ dulu.');
    }
    this.base = `${STORAGE_ENDPOINT}/${STORAGE_BUCKET}`;
    this.client = new AwsClient({
      accessKeyId: STORAGE_ACCESS_KEY,
      secretAccessKey: STORAGE_SECRET_KEY,
      region: env.STORAGE_REGION,
      service: 's3',
    });
  }

  async put(key: string, body: Uint8Array<ArrayBuffer>, contentType: string): Promise<void> {
    await this.send(key, { method: 'PUT', body, headers: { 'content-type': contentType } });
  }

  async get(key: string): Promise<Uint8Array> {
    return (await this.send(key, { method: 'GET' })).bytes();
  }

  async delete(key: string): Promise<void> {
    await this.send(key, { method: 'DELETE' });
  }

  async signedUrl(key: string, expiresSeconds: number): Promise<string> {
    const request = await this.client.sign(
      `${this.base}/${this.objectPath(key)}?X-Amz-Expires=${expiresSeconds}`,
      { method: 'GET', aws: { signQuery: true } },
    );
    return request.url.toString();
  }

  private async send(key: string, init: RequestInit): Promise<Response> {
    const res = await this.client.fetch(`${this.base}/${this.objectPath(key)}`, init);
    if (!res.ok) throw new Error(`Penyimpanan menjawab ${res.status} untuk ${init.method}.`);
    return res;
  }

  private objectPath(key: string): string {
    return key.split('/').map(encodeURIComponent).join('/');
  }
}
