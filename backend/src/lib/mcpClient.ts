import { Client } from '@modelcontextprotocol/sdk/client/index.js';
import { StreamableHTTPClientTransport } from '@modelcontextprotocol/sdk/client/streamableHttp.js';

const TIMEOUT_MS = 15_000;

/** Klien MCP yang hanya boleh memanggil tool dalam daftar izin. */
export class McpClient {
  private connection: Promise<Client> | null = null;

  constructor(
    private readonly url: string,
    private readonly allowedTools: readonly string[],
  ) {}

  async call(name: string, args: Record<string, unknown>): Promise<unknown> {
    if (!this.allowedTools.includes(name)) throw new Error(`Tool ${name} tidak diizinkan.`);
    this.connection ??= this.connect();
    try {
      const client = await this.connection;
      const result = await client.callTool({ name, arguments: args }, undefined, {
        timeout: TIMEOUT_MS,
      });
      if (result.isError) return null;
      return result.structuredContent ?? null;
    } catch (error) {
      // Panggilan berikutnya menyambung ulang.
      this.connection = null;
      throw error;
    }
  }

  private async connect(): Promise<Client> {
    const client = new Client({ name: 'gandengin', version: '0.1.0' });
    await client.connect(new StreamableHTTPClientTransport(new URL(this.url)), {
      timeout: TIMEOUT_MS,
    });
    return client;
  }
}
