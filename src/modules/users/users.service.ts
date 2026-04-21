import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { User } from '../../entities/user.entity';
import * as bcrypt from 'bcrypt';

@Injectable()
export class UsersService {
  constructor(
    @InjectRepository(User)
    private readonly userRepository: Repository<User>,
  ) {}

  async findByUsername(username: string): Promise<User | null> {
    return this.userRepository.findOne({ where: { username } });
  }

  async findById(id: number): Promise<User | null> {
    return this.userRepository.findOne({ where: { id } });
  }

  async validateUser(username: string, password: string): Promise<User | null> {
    const user = await this.findByUsername(username);
    if (!user) {
      return null;
    }

    const isPasswordValid = await bcrypt.compare(password, user.password);
    if (!isPasswordValid) {
      return null;
    }

    return user;
  }

  async updateRefreshToken(userId: number, refreshToken: string | null): Promise<void> {
    const hashedToken = refreshToken ? await bcrypt.hash(refreshToken, 10) : null;
    await this.userRepository.update(userId, { refreshToken: hashedToken });
  }

  async getUserIfRefreshTokenMatches(userId: number, refreshToken: string): Promise<User | null> {
    const user = await this.findById(userId);
    if (!user || !user.refreshToken) {
      return null;
    }

    const isRefreshTokenValid = await bcrypt.compare(refreshToken, user.refreshToken);
    if (!isRefreshTokenValid) {
      return null;
    }

    return user;
  }

  async createDefaultUser(): Promise<void> {
    const existingUser = await this.findByUsername('admin');
    if (existingUser) {
      return;
    }

    const hashedPassword = await bcrypt.hash('123456', 10);
    const user = this.userRepository.create({
      name: 'Administrator',
      username: 'admin',
      password: hashedPassword,
    });

    await this.userRepository.save(user);
  }
}
